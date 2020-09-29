get_screenshot(){
    echo -e "[$GREEN+$RESET] Getting Screenshots now"
    $HOME/tools/bugfinder/scripts/get_screenshot.sh $1
    echo -e "[$GREEN+$RESET] Screenshot Done"
}

run_nuclei(){
    echo -e "[$GREEN+$RESET] Running nuclei now"
    $HOME/tools/bugfinder/scripts/nuclei.sh $1
    echo -e "[$GREEN+$RESET] Nuclei Scan Done"
}

check_subtko(){
    echo -e "[$GREEN+$RESET] Checking for subdomain takeovers now"
    $HOME/tools/bugfinder/scripts/subtko.sh $1
    echo -e "[$GREEN+$RESET] Checking subdomain Takeover Done"
}

run_portscan(){
    echo -e "[$GREEN+$RESET] Running Portscan now"
    $HOME/tools/bugfinder/scripts/portscan.sh $1
    echo -e "[$GREEN+$RESET] Portscan Done"
}

run_smuggler(){
    echo -e "[$GREEN+$RESET] Running Smuggler now"
    $HOME/tools/bugfinder/scripts/smuggler.sh $1
    echo -e "[$GREEN+$RESET] Done"
}

get_jsfiles(){
    echo -e "[$GREEN+$RESET] Getting JS files now"
    $HOME/tools/bugfinder/scripts/get_jsfiles.sh $1
    echo -e "[$GREEN+$RESET] Getting JsFiles Done"
}

get_jssecrets(){
    echo -e "[$GREEN+$RESET] Getting JS Secrets now"
    $HOME/tools/bugfinder/scripts/get_jssecrets.sh $1
    echo -e "[$GREEN+$RESET] Getting JsSecrets Done"
}
get_endpoints(){
    echo -e "[$GREEN+$RESET] Getting endpooints and make wordlist now"
    $HOME/tools/bugfinder/scripts/get_endpoints.sh $1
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
    run_nuclei $url
    run_smuggler $url
    run_portscan $url
    get_jsfiles $url
    get_jssecrets $url
    get_endpoints $url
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
    get_screenshot $url
    run_nuclei $url
    check_subtko $url
    run_smuggler $url
    run_portscan $url
    get_jsfiles $url
    get_jssecrets $url
    get_endpoints $url
    echo -e "[$GREEN+$RESET] All Done, put your analysis hat now."
}

large_recon() {
    echo -e "[$GREEN+$RESET] Getting subdomains now"
    folder=$program
    mkdir -p $HOME/assets/$folder/subdomains

 #   findomain -f $file -u $HOME/assets/$folder/subdomains/findomain_domains.txt
  #  cat $file | assetfinder --subs-only >> $HOME/assets/$folder/subdomains/assetfinder_domains.txt
   # wget https://raw.githubusercontent.com/janmasarik/resolvers/master/resolvers.txt -O $HOME/assets/"$folder"/subdomains/resolvers.txt
#    amass enum -df $file -config "$HOME"/ReconPi/configs/config.ini -rf $HOME/assets/$folder/subdomains/resolvers.txt -o $HOME/assets/$folder/subdomains/ammas_domains.txt
    #subfinder -dL $file -all -config "$HOME"/ReconPi/configs/config.yaml -o $HOME/assets/$folder/subdomains/subfinder_domains.txt
    #chaos -dL $file -key "b868ac439b0be0895f3714b8dec7fb82417778cbd3596508fd38c8a286a810af" -o $HOME/assets/$folder/subdomains/chaos_domains.txt
    #cat $HOME/assets/$folder/subdomains/*domains.txt > $HOME/assets/$folder/subdomains/subdomains
    #sort -u $HOME/assets/$folder/subdomains/subdomains -o $HOME/assets/$folder/subdomains/subdomains
    #cat $HOME/assets/"$folder"/subdomains/subdomains | "$HOME"/go/bin/shuffledns -silent -r $HOME/assets/"$folder"/subdomains/resolvers.txt > $HOME/assets/"$folder"/subdomains/alive_subdomains
    #echo -e "[$GREEN+$RESET] Getting alive hosts.."
    #cat $HOME/assets/"$folder"/subdomains/alive_subdomains | "$HOME"/go/bin/httprobe -prefer-https | tee $HOME/assets/"$folder"/subdomains/hosts
    #echo -e "[$GREEN+$RESET] Subdomain Enumeration Done."

#    get_screenshot $program
 #   run_nuclei $program
  #  check_subtko $program
   # run_smuggler $program
   # run_portscan $program
    get_jsfiles $program
    get_jssecrets $program
    get_endpoints $program
    echo -e "[$GREEN+$RESET] All Done, put your analysis hat now."

}

while getopts ":d:p:f:SMh" opt; do
	case ${opt} in
		d ) url=$OPTARG
		    ;;
		S ) small_recon
		    ;;
		M ) medium_recon
		    ;;
        p ) program=$OPTARG
            ;;
        f ) file=$OPTARG
            large_recon
            ;;
		\? | h ) echo "Usage  :";
			 echo "         -d	Single Domain Recon";
			 echo "         -S	Perform Small Recon";
			 echo "         -M	Perform Medium Recon";
			 echo "         -p	Program Name";
			 echo "         -f  File with domains";
		         ;;
	esac
done
shift $((OPTIND -1))
