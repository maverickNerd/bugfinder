runNuclei() {
    hackerhandle="mavericknerd"
    mkdir -p $HOME/assets/$1/nucleiscan
	nuclei -l $HOME/assets/$1/subdomains/hosts -t generic-detections/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/generic-detections.txt
	echo "Nuclei CVEs Detection"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t cves/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/cve.txt
	echo  "Nuclei default-creds Check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t default-credentials/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/default-creds.txt
	echo  "Nuclei dns check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t dns/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/dns.txt
	echo  "Nuclei files check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t files/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/files.txt
	echo  "Nuclei Panels Check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t panels/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/panels.txt
	echo  "Nuclei Security-misconfiguration Check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t security-misconfiguration/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/security-misconfiguration.txt
	echo  "Nuclei Technologies Check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t technologies/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/technologies.txt
	echo  "Nuclei Tokens Check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t tokens/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/tokens.txt
	echo  "Nuclei Vulnerabilties Check"
	nuclei -l $HOME/assets/$1/subdomains/hosts -t vulnerabilities/ -c 50 -H "x-bug-bounty: $hackerhandle" -o $HOME/assets/$1/nucleiscan/vulnerabilties.txt
	echo -e "[$GREEN+$RESET] Nuclei Scan finished"
}
[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
runNuclei $1
