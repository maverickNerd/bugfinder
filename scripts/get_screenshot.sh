get_Screenshots() {
# Bug in aquatone, once it gets fixed, will enable aquatone on x86 also.
	mkdir -p $HOME/assets/$1/screenshots
    arch=`uname -m`
	if [[ "$arch" == "x86_64" ]]; then
        python3 $HOME/tools/EyeWitness/Python/EyeWitness.py -f $HOME/assets/$1/subdomains/hosts --no-prompt -d $HOME/assets/$1/screenshots/
    else
        "$HOME"/go/bin/aquatone -http-timeout 10000 -out $HOME/assets/$1/screenshots/ < $HOME/assets/$1/subdomains/hosts
    fi
	echo -e "[$GREEN+$RESET] Screenshot Gathering finished"
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
get_Screenshots $1
