#!/bin/bash

# Tries bin/install-tuple with a stand-in for the network and for Tuple itself.
# Run with: tests/install-tuple.sh

script=$(realpath "$(dirname "$0")/../bin/install-tuple")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0

# setup <name>: a fresh home, with fake curl, ss and tuple ahead on the PATH.
setup() {
  dir="$work/$1"
  mkdir -p "$dir/fake" "$dir/home/.local/bin" "$dir/run"
  printf '\x7fELFnew build' > "$dir/build"
  sum=$(sha256sum "$dir/build" | cut -d' ' -f1)
  echo "{\"version\":\"v2026_12_29.0\",\"sha256\":\"$sum\",\"url\":\"https://evil.test/tuple\"}" > "$dir/release"
  cat > "$dir/fake/curl" <<F
#!/bin/bash
echo "\$*" >> "$dir/curl.log"
[[ -e "$dir/no-network" ]] && exit 6
out=; while (( \$# )); do [[ \$1 == -o ]] && { out=\$2; shift; }; shift; done
if [[ \$out ]]; then cp "$dir/build" "\$out"; else cat "$dir/release"; fi
F
  printf '#!/bin/bash\n[[ -e "%s/up" ]] && echo listening\ntrue\n' "$dir" > "$dir/fake/ss"
  chmod +x "$dir/fake/"*
}
installed() { # an older Tuple that logs what it is asked
  cat > "$dir/home/.local/bin/tuple" <<F
#!/bin/bash
echo "\$*" >> "$dir/tuple.log"
[[ \$1 == state ]] && echo '{"in_call": '\$(cat "$dir/in-call" 2>/dev/null || echo false)'}'
[[ \$1 == stop ]] && rm -f "$dir/up"
true
F
  chmod +x "$dir/home/.local/bin/tuple"
}
run() { HOME="$dir/home" XDG_RUNTIME_DIR="$dir/run" PATH="$dir/home/.local/bin:$dir/fake:/usr/bin" timeout 20 bash "$script" "$@" > "$dir/out" 2>&1; code=$?; }
target() { cat "$dir/home/.local/bin/tuple" 2>/dev/null | head -c 13; }
check() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; sed 's/^/      /' "$dir/out"; fails=$((fails + 1)); fi; }
leftovers() { compgen -G "$dir/home/.local/bin/.tuple.*" >/dev/null; }

setup fresh; run --yes
check "installs when there is none" '(( code == 0 )) && [[ $(target | tail -c 9) == "new build" && -x $dir/home/.local/bin/tuple ]]'
check "downloads from Tuple's releases, not the answer's address" 'grep -q "https://tuple-client-releases.s3.amazonaws.com/linux/v2026_12_29.0/" "$dir/curl.log" && ! grep -q evil "$dir/curl.log"'
run --yes
check "leaves the latest alone" '(( code == 0 )) && grep -q "already installed" "$dir/out"'

setup update; installed; touch "$dir/up"; run --yes
check "updates and stops the old one" '(( code == 0 )) && [[ $(target | tail -c 9) == "new build" ]] && grep -qx stop "$dir/tuple.log"'

setup call; installed; touch "$dir/up"; echo true > "$dir/in-call"; run --yes
check "refuses during a call" '(( code == 1 )) && ! grep -qx stop "$dir/tuple.log" && [[ $(target) == "#!/bin/bash"* ]]'

setup sum; installed; printf '\x7fELFtampered' > "$dir/build"; run --yes
check "refuses a wrong checksum" '(( code == 1 )) && grep -q "checksum" "$dir/out" && [[ $(target) == "#!/bin/bash"* ]] && ! leftovers'

setup page; printf '<html>not found' > "$dir/build"; sed -i "s/[0-9a-f]\{64\}/$(sha256sum "$dir/build" | cut -d' ' -f1)/" "$dir/release"; run --yes
check "refuses what isn't a program" '(( code == 1 )) && [[ ! -e $dir/home/.local/bin/tuple ]] && ! leftovers'

setup odd; echo '{"version":"v1/../../x","sha256":"zz"}' > "$dir/release"; run --yes
check "refuses an odd answer" '(( code == 1 )) && grep -q "understand" "$dir/out"'

setup offline; touch "$dir/no-network"; run --yes
check "says so without a network" '(( code == 1 )) && grep -q "reach" "$dir/out"'

setup locked; installed; chmod a-w "$dir/home/.local/bin/tuple"; run --yes
check "leaves another's install alone" '(( code == 1 )) && grep -q "isn.t yours" "$dir/out"'

exit $(( fails > 0 ))
