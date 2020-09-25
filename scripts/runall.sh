get_screenshot(){
    echo -e "[$GREEN+$RESET] Getting Screenshots now"
    $HOME/tools/bugfinder/scripts/get_screenshot.sh $url
    echo -e "[$GREEN+$RESET] Screenshot Done"
}

run_nuclei(){
    echo -e "[$GREEN+$RESET] Running nuclei now"
    $HOME/tools/bugfinder/scripts/nuclei.sh $url
    echo -e "[$GREEN+$RESET] Nuclei Scan Done"
}

check_subtko(){
    echo -e "[$GREEN+$RESET] Checking for subdomain takeovers now"
    $HOME/tools/bugfinder/scripts/subtko.sh $url
    echo -e "[$GREEN+$RESET] Checking subdomain Takeover Done"
}

run_portscan(){
    echo -e "[$GREEN+$RESET] Running Portscan now"
    $HOME/tools/bugfinder/scripts/portscan.sh $url
    echo -e "[$GREEN+$RESET] Portscan Done"
}

run_smuggler(){
    echo -e "[$GREEN+$RESET] Running Smuggler now"
    $HOME/tools/bugfinder/scripts/smuggler.sh $url
    echo -e "[$GREEN+$RESET] Done"
}

get_jsfiles(){
    echo -e "[$GREEN+$RESET] Getting JS files now"
    $HOME/tools/bugfinder/scripts/get_jsfiles.sh $url
    echo -e "[$GREEN+$RESET] Getting JsFiles Done"
}

get_jssecrets(){
    echo -e "[$GREEN+$RESET] Getting JS Secrets now"
    $HOME/tools/bugfinder/scripts/get_jssecrets.sh $url
    echo -e "[$GREEN+$RESET] Getting JsSecrets Done"
}
get_endpoints(){
    echo -e "[$GREEN+$RESET] Getting endpooints and make wordlist now"
    $HOME/tools/bugfinder/scripts/get_endpoints.sh $url
    echo -e "[$GREEN+$RESET] Getting Endpoints Done"
}

small_recon() {
    echo -e "[$GREEN+$RESET] Resolving single subdomain now"
    $HOME/tools/bugfinder/scripts/single.sh $url
#    export url=$url
#    export -f run_nuclei && export -f run_portscan && export -f run_smuggler && export -f get_jsfiles
#    parallel ::: run_nuclei run_smuggler run_portscan get_jsfiles ::: $url
#    export -f get_jssecrets && export -f get_endpoints
#    parallel ::: get_jssecrets get_endpoints ::: $url
    run_nuclei
    run_smuggler
    run_portscan
    get_jsfiles
    get_jssecrets
    get_endpoints
    echo -e "[$GREEN+$RESET] All Done, put your analysis hat now."
}

medium_recon(){
    echo -e "[$GREEN+$RESET] Getting subdomains now"
    $HOME/tools/bugfinder/scripts/get_subdomains.sh $url
#    export url=$url
#    export -f get_screenshot && export -f run_nuclei && export -f check_subtko && export -f run_portscan && export -f run_smuggler && export -f get_jsfiles
#    parallel ::: get_screenshot run_nuclei check_subtko run_smuggler run_portscan get_jsfiles ::: $url
#    export -f get_jssecrets && export -f get_endpoints
#    parallel ::: get_jssecrets get_endpoints ::: $url
    get_screenshot
    run_nuclei
    check_subtko
    run_smuggler
    run_portscan
    get_jsfiles
    get_jssecrets
    get_endpoints
    echo -e "[$GREEN+$RESET] All Done, put your analysis hat now."
}

while getopts ":d:SMh" opt; do
	case ${opt} in
		d ) url=$OPTARG
		    ;;
		S ) small_recon
		    ;;
		M ) medium_recon
		    ;;
		\? | h ) echo "Usage  :";
			 echo "         -d	Single Domain Recon";
			 echo "         -S	Perform Small Recon";
			 echo "         -M	Perform Medium Recon";
		         ;;
		: ) echo "Invalid Argument";
		     ;;
	esac
done
shift $((OPTIND -1))
