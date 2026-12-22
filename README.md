# trouble

Alpine based troubleshooting toolbox for containers and Kubernetes
(`linux/amd64`, `linux/arm64`).

```sh
docker run -it --rm --name trouble hasanalperen/trouble

kubectl run tmp-shell --rm -i --tty --image hasanalperen/trouble

# share a pod's network namespace
kubectl debug -it <pod> --image hasanalperen/trouble --target <container>
```

## Tools

| Area | Tools |
| --- | --- |
| L2-L4 | `ip`/`ss` (iproute2), `ping`, `mtr`, `traceroute`, `tcptraceroute`, `nmap`, `nping`, `arp-scan`, `nc`, `socat`, `iperf3`, `iftop`, `ethtool`, `conntrack`, `nft`, `ipcalc`, `scapy` |
| Capture | `tcpdump`, `tshark`, `ngrep` |
| DNS / DHCP | `dig`, `nslookup`, `host`, `drill`, `doggo`, `dhcping`, `whois` |
| HTTP / TLS | `curl`, `http` (httpie), `xh`, `websocat`, `ab`, `openssl`, `ssh`, `swaks`, `speedtest-cli` |
| Data stores | `psql`, `mariadb`, `mongodump`/`mongorestore`/..., `redis-cli` (valkey-cli), `kcat` |
| System | `ps`, `htop`, `lsof`, `strace`, `ltrace`, `snmpwalk`, `gping` |
| Shell | `zsh` + oh-my-zsh, `bash`, `vim`, `git`, `jq`, `yq`, `fzf`, `bat`, `lsd`, `less` |

## Security

CI builds the image, scans it with Trivy and refuses to push when a fixable
HIGH/CRITICAL vulnerability is found. It also rebuilds weekly with fresh apk
packages. Fixes that are not yet backported to the stable Alpine branch are
pinned from edge; see the comments in the `Dockerfile`.
