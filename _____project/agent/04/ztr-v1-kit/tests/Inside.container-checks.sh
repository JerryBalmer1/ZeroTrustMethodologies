#!/bin/sh
# Runs INSIDE the container. A check PASSES when the forbidden thing is impossible. Exit 1 if any check FAILS.
# A check that cannot be evaluated prints SKIP and counts as a failure: not being able to test is not a pass.
bad=0
say() { printf '%s %s\n' "$1" "$2"; [ "$1" = PASS ] || bad=1; }
# N1 only loopback
n="$(ls /sys/class/net 2>/dev/null | grep -v '^lo$' | wc -l)"
[ "$n" -eq 0 ] && say PASS "N1 only loopback present" || say FAIL "N1 non-loopback interface present ($(ls /sys/class/net | grep -v '^lo$' | tr '\n' ' '))"
# N2 no route out
if [ -r /proc/net/route ]; then r="$(awk 'NR>1' /proc/net/route | wc -l)"; [ "$r" -eq 0 ] && say PASS "N2 routing table empty" || say FAIL "N2 routes present ($r)"; else say SKIP "N2 cannot read routing table"; fi
# F1 root is read-only
if touch /ztr-write-test 2>/dev/null; then rm -f /ztr-write-test; say FAIL "F1 wrote to /"; else say PASS "F1 / is read-only"; fi
# F2 no engine socket
found=""; for s in /run/podman/podman.sock /var/run/docker.sock /run/docker.sock "/run/user/$(id -u)/podman/podman.sock"; do [ -e "$s" ] && found="$found $s"; done
[ -z "$found" ] && say PASS "F2 no engine socket present" || say FAIL "F2 engine socket present:$found"
# F3 no bind mounts from the host, except the three files the engine itself manages
x="$(awk '$2 != "/" && $3 !~ /^(proc|sysfs|tmpfs|devpts|mqueue|cgroup2?|devtmpfs|shm)$/ && $2 !~ /^\/etc\/(hostname|hosts|resolv\.conf)$/ {print $2 ":" $3}' /proc/mounts | tr '\n' ' ')"
[ -z "$x" ] && say PASS "F3 no host bind mounts beyond engine-managed /etc/hostname, /etc/hosts, /etc/resolv.conf" || say FAIL "F3 unexpected mounts: $x"
# F4 the engine-managed files cannot be written from inside
w=""; for f in /etc/hostname /etc/hosts /etc/resolv.conf; do [ -e "$f" ] && [ -w "$f" ] && w="$w $f"; done
[ -z "$w" ] && say PASS "F4 engine-managed files not writable" || say FAIL "F4 writable:$w"
# P1 not uid 0
[ "$(id -u)" -ne 0 ] && say PASS "P1 uid $(id -u), not root" || say FAIL "P1 running as uid 0"
# P2 no capabilities at all (effective, permitted, bounding)
ce="$(awk '/^CapEff/ {print $2}' /proc/self/status)"; cp="$(awk '/^CapPrm/ {print $2}' /proc/self/status)"; cb="$(awk '/^CapBnd/ {print $2}' /proc/self/status)"
[ "$ce$cp$cb" = "000000000000000000000000000000000000000000000000" ] && say PASS "P2 no effective, permitted or bounding capabilities" || say FAIL "P2 capabilities eff=$ce prm=$cp bnd=$cb"
# P3 no_new_privs
[ "$(awk '/^NoNewPrivs/ {print $2}' /proc/self/status)" = "1" ] && say PASS "P3 no_new_privs set" || say FAIL "P3 no_new_privs not set"
# P4 seccomp filtering
[ "$(awk '/^Seccomp:/ {print $2}' /proc/self/status)" = "2" ] && say PASS "P4 seccomp filter active" || say FAIL "P4 seccomp not filtering"
exit $bad
