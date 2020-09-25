checkTakeovers() {
	"$HOME"/go/bin/subjack -w $HOME/assets/$1/subdomains/hosts -a -ssl -t 50 -v -c "$HOME"/go/src/github.com/haccer/subjack/fingerprints.json -o $HOME/assets/$1/subdomains/all-takeover-checks.txt -ssl
	grep -v "Not Vulnerable" < $HOME/assets/$1/subdomains/all-takeover-checks.txt > $HOME/assets/$1/subdomains/takeovers
	rm $HOME/assets/$1/subdomains/all-takeover-checks.txt

	vulnto=$(cat $HOME/assets/$1/subdomains/takeovers)
	if [[ $vulnto == *i* ]]; then
		echo -e "[$GREEN+$RESET] Possible subdomain takeovers:"
		for line in $HOME/assets/$1/subdomains/takeovers; do
			echo -e "[$GREEN+$RESET] --> $vulnto "
		done
	else
		echo -e "[$GREEN+$RESET] No takeovers found."
	fi

	startFunction "nuclei to check takeover"
	cat $HOME/assets/$1/subdomains/hosts | nuclei -t subdomain-takeover/ -c 50 -o $HOME/assets/$1/subdomains/nuclei-takeover-checks.txt
	vulnto=$(cat $HOME/assets/$1/subdomains/nuclei-takeover-checks.txt)
	if [[ $vulnto != "" ]]; then
		echo -e "[$GREEN+$RESET] Possible subdomain takeovers:"
		for line in $HOME/assets/$1/subdomains/nuclei-takeover-checks.txt; do
			echo -e "[$GREEN+$RESET] --> $vulnto "
		done
	else
		echo -e "[$GREEN+$RESET] No takeovers found."
	fi
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
checkTakeovers $1
