runall(){
#Uncomment single if you have only a single domain in scope, and comment get_subdomains.sh line
    #echo -e "[$GREEN+$RESET] Resolving single subdomain now"
    #$HOME/tools/bugfinder/scripts/single.sh $1
    echo -e "[$GREEN+$RESET] Getting subdomains now"
    $HOME/tools/bugfinder/scripts/get_subdomains.sh $1
    echo -e "[$GREEN+$RESET] Getting Screenshots now"
    $HOME/tools/bugfinder/scripts/get_screenshot.sh $1
    echo -e "[$GREEN+$RESET] Getting JS files now"
    $HOME/tools/bugfinder/scripts/get_jsfiles.sh $1
    echo -e "[$GREEN+$RESET] Getting JS Secrets now"
    $HOME/tools/bugfinder/scripts/get_jssecrets.sh $1
    echo -e "[$GREEN+$RESET] Getting endpooints and make wordlist now"
    $HOME/tools/bugfinder/scripts/get_endpoints.sh $1
    echo -e "[$GREEN+$RESET] Running nuclei now"
    $HOME/tools/bugfinder/scripts/nuclei.sh $1
    echo -e "[$GREEN+$RESET] Checking for subdomain takeovers now"
    $HOME/tools/bugfinder/scripts/subtko.sh $1
    echo -e "[$GREEN+$RESET] Running Portscan now"
    $HOME/tools/bugfinder/scripts/portscan.sh $1
    echo -e "[$GREEN+$RESET] Running Smuggler now"
    $HOME/tools/bugfinder/scripts/smuggler.sh $1
    echo -e "[$GREEN+$RESET] All done, exiting now"
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
runall $1
