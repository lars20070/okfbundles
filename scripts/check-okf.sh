#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob dotglob

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd -- "${script_dir}/.." && pwd)
okf_dir="${repo_root}/okf"

# OKF spec versions a bundle may declare in its root index.md. okfctl validates
# against the floor of the spec version it targets and does not reject other
# declared versions, so this list is the repo's own gate. Add a version only
# after checking that the pinned okfctl in CI still validates it; v0.2 bundles
# stay accepted but are not upgraded.
okf_versions=("0.2" "0.3")

# The accepted declarations as a message fragment:
# okf_version: "0.2" or okf_version: "0.3"
accepted=""
for version in "${okf_versions[@]}"; do
	accepted+="${accepted:+ or }okf_version: \"${version}\""
done

work_dir=$(mktemp -d)
trap 'rm -rf "${work_dir}"' EXIT

if ! command -v okfctl >/dev/null 2>&1; then
	echo "okfctl is required (https://github.com/cwest/okfctl) to validate OKF bundles" >&2
	exit 1
fi

status=0

# Checks 2 to 5 for one bundle. Prints its own diagnostics and records problems in
# `status` rather than returning non-zero, so it can be called as a plain
# command: that keeps `set -e` active inside it, and lets every bundle be
# checked even after one fails.
check_bundle() {
	local zip=$1
	local dest="${work_dir}/${zip##*/}"
	local name=${zip##*/}
	name=${name%.okf.zip}

	# 2. archive must be healthy (extraction verifies every entry's CRC)
	if ! unzip -qq "${zip}" -d "${dest}"; then
		echo "failed to unzip, archive may be corrupt (${name})"
		status=1
		return 0
	fi
	# mask macOS zip cruft anywhere in the tree; it's not part of the bundle
	find "${dest}" -depth \( -name '__MACOSX' -o -name '.DS_Store' \) -exec rm -rf {} +

	# 3. the archive holds a single root directory, without .okflintrc.json
	local entries=("${dest}"/*)
	if [[ ${#entries[@]} -ne 1 ]]; then
		echo "expected exactly one top-level entry in the archive, found ${#entries[@]} (${name})"
		status=1
		return 0
	fi

	local root="${entries[0]}"
	if [[ ! -d "${root}" ]]; then
		echo "top-level entry '${root##*/}' is not a directory (${name})"
		status=1
		return 0
	fi

	if [[ -f "${root}/.okflintrc.json" ]]; then
		echo "root directory '${root##*/}' must not contain .okflintrc.json (${name})"
		status=1
		return 0
	fi

	# 4. the root index.md must declare okf_version as one of: ${accepted};
	# okfctl validate treats the declaration as optional, so it's enforced here
	if [[ ! -f "${root}/index.md" ]]; then
		echo "root directory '${root##*/}' is missing index.md (${name})"
		status=1
		return 0
	fi
	# The value of the first exact `okf_version: "<value>"` line inside the
	# leading frontmatter block. Empty when the block is missing or unclosed, or
	# no line matches exactly: an unquoted value or a trailing comment is not
	# accepted.
	local declared
	declared=$(awk '
		NR == 1 { if ($0 != "---") exit; open = 1; next }
		$0 == "---" { closed = 1; exit }
		!seen && /^okf_version: "[^"]*"$/ {
			seen = 1
			value = $0
			sub(/^okf_version: "/, "", value)
			sub(/"$/, "", value)
		}
		END { if (open && closed) print value }
	' "${root}/index.md")
	local known=0 version
	for version in "${okf_versions[@]}"; do
		if [[ "${declared}" == "${version}" ]]; then
			known=1
		fi
	done
	if [[ "${known}" -ne 1 ]]; then
		if [[ -n "${declared}" ]]; then
			echo "root index.md declares unsupported okf_version \"${declared}\", expected one of: ${accepted} (${name})"
		else
			echo "root index.md frontmatter must contain exactly one of these lines, with nothing after the closing quote: ${accepted} (${name})"
		fi
		status=1
		return 0
	fi

	# 5. the bundle must conform to the OKF spec floor. --no-ignore walks
	# the whole tree: okfctl otherwise skips directories such as vendor/, build/
	# or env/, but in a distributed bundle those hold content too
	local output
	if ! output=$(okfctl validate --no-ignore "${root}" 2>&1); then
		[[ -n "${output}" ]] && echo "${output}"
		echo "failed okfctl validate (${name})"
		status=1
		return 0
	fi
	# replace okfctl's generic OK line with one naming the bundle, keeping any
	# other output (e.g. advisory warnings)
	output=$(grep -v '^OK: ' <<<"${output}" || true)
	[[ -n "${output}" ]] && echo "${output}"
	echo "OK, conforms to OKF v${declared} (${name})"
}

# 1. okf/ folder must contain only *.okf.zip files (macOS metadata is masked)
bad=$(find "${okf_dir}" -mindepth 1 -maxdepth 1 \
	! -name '*.okf.zip' ! -name '__MACOSX' ! -name '.DS_Store')
if [[ -n "${bad}" ]]; then
	echo "okf/ must contain only *.okf.zip files, found:"
	echo "${bad}"
	exit 1
fi

for zip in "${okf_dir}"/*.okf.zip; do
	check_bundle "${zip}"
done

exit "${status}"
