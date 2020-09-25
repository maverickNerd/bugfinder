portscan(){
    mkdir -p $HOME/assets/$1/portscan
    cat $HOME/assets/$1/subdomains/alive_subdomains | naabu -p - -silent -no-probe -exclude-cdn -nmap -config "$HOME"/ReconPi/configs/naabu.conf
    mv reconpi-nmap* $HOME/assets/$1/portscan/
    echo -e "[$GREEN+$RESET] Port Scan finished"

    echo -e "[$GREEN+$RESET] Running Brutespray now"
    brutespray --file $HOME/assets/$1/portscan/reconpi-nmap.gnmap --threads 10 --hosts 5 -o $HOME/assets/$1/portscan/
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
portscan $1
