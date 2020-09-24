subdomain() {
	if [[ -z $1 ]]; then
		echo "Usage: subdomains example.com"
	else
    domain=$1
	root=$(echo $1 | unfurl -u format "%S%r")
    mkdir -p $HOME/assets/"$domain"/subdomains
    echo "[+] Using Subfinder"
    "$HOME"/go/bin/subfinder -d "$domain" -all -config "$HOME"/ReconPi/configs/config.yaml -o $HOME/assets/"$domain"/subdomains/subfinder_"$root".txt
    echo -e "[$GREEN+$RESET] Done, next."

    echo "[+] Using Assetfinder"
    "$HOME"/go/bin/assetfinder --subs-only "$domain" > $HOME/assets/"$domain"/subdomains/assetfinder_"$root".txt
    echo -e "[$GREEN+$RESET] Done, next."

    echo "[+] Starting Amass"
    wget https://raw.githubusercontent.com/janmasarik/resolvers/master/resolvers.txt -O $HOME/assets/"$domain"/subdomains/resolvers.txt
    "$HOME"/go/bin/amass enum -d "$domain" -config "$HOME"/ReconPi/configs/config.ini -rf $HOME/assets/"$domain"/subdomains/resolvers.txt -o $HOME/assets/"$domain"/subdomains/amass_"$root".txt
    echo -e "[$GREEN+$RESET] Done, next."

    echo "[+] Starting Findomain"
    findomain -t "$domain" -u $HOME/assets/"$domain"/subdomains/findomain_"$root".txt
    echo -e "[$GREEN+$RESET] Done, next."

    echo "[+] Starting Chaos"
    chaos -d "$domain" -key "b868ac439b0be0895f3714b8dec7fb82417778cbd3596508fd38c8a286a810af" -o $HOME/assets/"$domain"/subdomains/chaos_"$root".txt
    echo -e "[$GREEN+$RESET] Done, next."

    echo "[+] Gathering More Subdomains"
    curl -s "https://rapiddns.io/subdomain/$domain?full=1#result" | grep -oaEi "https?://[^\"\\'> ]+" | grep $1 | sed 's/https\?:\/\///' | cut -d "/" -f3 | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://otx.alienvault.com/api/v1/indicators/domain/$1/passive_dns" | jq -r ".passive_dns[].hostname" | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://jldc.me/anubis/subdomains/$1" | jq -r '.' | cut -d '"' -f2 | cut -d '[' -f1 | cut -d ']' -f1 | grep . | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "http://web.archive.org/cdx/search/cdx?url=*.$1/*&output=text&fl=original&collapse=urlkey" | sort | sed -e 's_https*://__' -e "s/\/.*//" -e 's/:.*//' -e 's/^www\.//' | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://certspotter.com/api/v0/certs?domain=$1" | jq '.[].dns_names[]' 2> /dev/null | sed 's/\"//g' | sed 's/\*\.//g' | grep -w $1\$ | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://crt.sh/?q=%.$1&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://dns.bufferover.run/dns?q=.$1" | jq -r .FDNS_A[] 2>/dev/null | cut -d ',' -f2 | grep -o "\w.*$1" | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://dns.bufferover.run/dns?q=.$1" | jq -r .RDNS[] 2>/dev/null | cut -d ',' -f2 | grep -o "\w.*$1" | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://tls.bufferover.run/dns?q=.$1" | jq -r .Results 2>/dev/null | cut -d ',' -f3 | grep -o "\w.*$1"| sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://api.hackertarget.com/hostsearch/?q=$1" | cut -d ',' -f1 | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://riddler.io/search/exportcsv?q=pld:$1" | grep -o "\w.*$1" | cut -d ',' -f6 | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://www.threatcrowd.org/searchApi/v2/domain/report/?domain=$1" | jq '.subdomains' | cut -d '"' -f2 | cut -d '[' -f1 | cut -d ']' -f1 | grep . | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://api.threatminer.org/v2/domain.php?q=$1&rt=5" | jq -r '.results[]' | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://urlscan.io/api/v1/search/?q=domain:$1" | jq -r '.results[].page.domain' | grep $1 | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    curl -s "https://www.virustotal.com/ui/domains/$1/subdomains?limit=40" | grep '"id":' | cut -d '"' -f4 | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    csrftoken=$(curl -ILs https://dnsdumpster.com | grep csrftoken | cut -d " " -f2 | cut -d "=" -f2 | tr -d ";")
    curl -s --header "Host:dnsdumpster.com" --referer https://dnsdumpster.com --user-agent "Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:45.0) Gecko/20100101 Firefox/45.0" --data "csrfmiddlewaretoken=$csrftoken&targetip=$1" --cookie "csrftoken=$csrftoken; _ga=GA1.2.1737013576.1458811829; _gat=1" https://dnsdumpster.com >> $HOME/assets/"$domain"/subdomains/dnsdumpster_"$root".html
    cat $HOME/assets/"$domain"/subdomains/dnsdumpster_"$root".html | grep "https://api.hackertarget.com/httpheaders" | grep -o "\w.*$1" | cut -d "/" -f7 | grep '.' | sort -u >> $HOME/assets/"$domain"/subdomains/moresubdomains_"$root".txt
    echo -e "[$GREEN+$RESET] Done, next."
    echo -e "[$GREEN+$RESET] Combining and sorting results.."
    cat $HOME/assets/"$domain"/subdomains/*"$root".txt | sort -u > $HOME/assets/"$domain"/subdomains/subdomains
    echo -e "[$GREEN+$RESET] Resolving subdomains.."
    cat $HOME/assets/"$domain"/subdomains/subdomains | sort -u | "$HOME"/go/bin/shuffledns -silent -d "$domain" -r $HOME/assets/"$domain"/subdomains/resolvers.txt > $HOME/assets/"$domain"/subdomains/all_subdomains
    rm $HOME/assets/"$domain"/subdomains/subdomains

    all_subdomains="$(wc -l<$HOME/assets/"$domain"/subdomains/all_subdomains)"

    #If total alive subdomains are less than 500, run dnsgen otherwise altdns, this is done to keep script efficient.
    if [ "$all_subdomains" -lt 500 ]; then
        echo -e "[$GREEN+$RESET] Running dnsgen to mutate subdomains and resolving them.."
        cat $HOME/assets/"$domain"/subdomains/all_subdomains | dnsgen - | sort -u | shuffledns -silent -d "$domain" -r $HOME/assets/"$domain"/subdomains/resolvers.txt -o $HOME/assets/"$domain"/subdomains/dnsgen_"$root".txt
        cat $HOME/assets/"$domain"/subdomains/dnsgen_"$root".txt | sort -u >> $HOME/assets/"$domain"/subdomains/all_subdomains
    else
        echo -e "[$GREEN+$RESET] Running altdns to mutate subdomains and resolving them.."
        altdns -i $HOME/assets/"$domain"/subdomains/all_subdomains -w "$HOME"/ReconPi/wordlists/words_permutation.txt -o $HOME/assets/"$domain"/subdomains/altdns_"$root".txt
        cat $HOME/assets/"$domain"/subdomains/altdns_"$root".txt | shuffledns -silent -d "$domain" -r $HOME/assets/"$domain"/subdomains/resolvers.txt >> $HOME/assets/"$domain"/subdomains/all_subdomains
    fi
    
    cat $HOME/assets/"$domain"/subdomains/all_subdomains | sort -u | "$HOME"/go/bin/shuffledns -silent -d "$domain" -r $HOME/assets/"$domain"/subdomains/resolvers.txt > $HOME/assets/"$domain"/subdomains/alive_subdomains
    rm -rf $HOME/assets/"$domain"/subdomains/*"$root".txt
    rm -rf $HOME/assets/"$domain"/subdomains/dnsdumpster_"$root".html

    echo -e "[$GREEN+$RESET] Getting alive hosts.."
    cat $HOME/assets/"$domain"/subdomains/alive_subdomains | "$HOME"/go/bin/httprobe -prefer-https | tee $HOME/assets/"$domain"/subdomains/hosts
    echo -e "[$GREEN+$RESET] Done."
    fi
}

#Vhost Discovery
vhost() {
	if [[ -z $1 ]]; then
		echo "Usage: vhost https://example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		ffuf -mc all -c -u $1 -H "Host: FUZZ.$domain" -w $HOME/tools/wordlists/vhost.txt -acc "www" -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -t 100 | tee vhost-$root.txt
	fi
}

vhost1() {
	if [[ -z $1 ]]; then
		echo "Usage: vhost1 https://example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		ffuf -mc all -c -u $1 -H "Host: FUZZ" -w $HOME/tools/wordlists/vhost.txt -ac -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -t 100 | tee vhost-$root.txt
	fi
}

fuzz_simple() {
	if [[ -z $1 ]]; then
		echo "Usage: fuzz https://example.com/FUZZ wordlist"
	else
		ffuf -c -w $2 -u $1 -mc all -ac
	fi
}
#Content Discovery
fuzz() {
	if [[ -z $1 ]]; then
		echo "Usage: fuzz https://example.com/FUZZ wordlist"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		ffuf -c -w $2 -u $1 -H "X-Forwarded-For: 127.0.0.1" -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -e /,~,.txt,.db,.bak,.js,.php,.bak,.txt,.asp,.aspx,.jsp,.html,.zip,.jar,.json,.old,.gz,.shtml,.log,.swp,.yaml,.yml,.config,.save,.rsa,.ppk,.sql -recursion -recursion-depth 2 -t 100 -ac -o fuzz-"$root".html -of html
	fi
}

fuzzall() {
	if [[ -z $1 ]]; then
		echo "Usage: fuzzall hosts.txt wordlist"
	else
		cat $1 | xargs -P10 -I {} sh -c 'url="{}"; ffuf -u "{}/FUZZ" -w $2 -mc all -c -H "X-Forwarded-For: 127.0.0.1" -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -ac -o ${url##*/}-${url%%:*}.html -t 50 -e /,~,.txt,.db,.bak,.js,.php,.bak,.txt,.asp,.aspx,.jsp,.html,.zip,.jar,.sql,.json,.old,.gz,.shtml,.log,.swp,.yaml,.yml,.config,.save,.rsa,.ppk -recursion -recursion-depth 2 -maxtime-job 500 -of html'
	fi
}
startfuzz() {
	if [[ -z $1 ]]; then
		echo "Usage: startfuzz https://example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		python3 $HOME/tools/dirsearch/dirsearch.py -u $1 -E -t 300 | tee diresearch-$root.txt
	fi
}

blc() {
	if [[ -z $1 ]]; then
		echo "Usage: blc https://example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		blc $1 | sort -u | grep "BROKEN" | tee brokenlinks-$root.txt
	fi
}

jsscan() {
	if [[ -z $1 ]]; then
		echo "Usage: jsscan hosts.txt outdir"
	else
		$HOME/tools/jsscan/jsscan.sh -l $1 -esmw -o $2
	fi
}

# Custom Wordlist
wordlist() {
	if [[ -z $1 ]]; then
		echo "Usage: wordlist example.com spider.txt subdomain.txt"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		echo $domain | gau | wordlistgen -qv | sort -u > wordlistgen-$root.txt
		cat $2 | unfurl paths | tok | sort -u > unfurl_wordlist-$root.txt
		cat $3 | xargs -n1 -i{} curl  -s "https://otx.alienvault.com/otxapi/indicator/hostname/url_list/{}?limit=100&page=1"|jq '.url_list[].url'|sed 's/"//g'|unfurl paths| sed 's/^.//' | tok > otx_wordlist-$root.txt
		if ! [ -e cwff_wordlist-$root ]; then
			python3 $HOME/tools/bugfinder/cwff/cwff.py $domain --subdomains --recursive --connected-websites --juicy-files --use-filter-model -o cwff_wordlist-$root
		fi
		cat wordlistgen-$root.txt unfurl_wordlist-$root.txt otx_wordlist-$root.txt cwff_wordlist-$root/endpoints.txt | sort -u > wordlist-$root.txt
		fi
	}

# Custom Wordlist
wordlisthosts() {
	if [[ -z $1 ]]; then
		echo "Usage: wordlisthosts hosts.txt"
	else
		cat $1 | gau -subs | wordlistgen -qv | sort -u > wordlist-allhosts.txt
	fi
}

paramlist() { 
	if [[ -z $1 ]]; then
		echo "Usage: paramlist example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		echo $1 | gau | grep $domain | grep "?" | unfurl keys | sort -u | tee param-$root.txt
		if ! [ -e cwff_wordlist-$root ]; then
			python3 $HOME/tools/bugfinder/cwff/cwff.py $domain --subdomains --recursive --connected-websites --juicy-files --use-filter-model -o cwff_wordlist-$root
		fi
		cat param-$root.txt cwff_wordlist-$root/parameters.txt | sort -u > params-$root.txt
		fi
	}

paramlisthosts() { 
	if [[ -z $1 ]]; then
		echo "Usage: paramlisthosts hosts.txt"
	else
		cat $1 | gau | grep "?" | unfurl keys | sort -u | tee paramall.txt
	fi
}

arjun() {
	if [[ -z $1 ]]; then
		echo "Usage: arjun example.com"
	else
		echo $1 | gau | grep "?" | anti-burl | awk '{print $4}' | sort -u  | xargs -I %% python3 $HOME/tools/Arjun/arjun.py --urls %% --get -t 10 -f $HOME/tools/Arjun/db/params.txt
	fi
}

paramspi() {
	if [[ -z $1 ]]; then
		echo "Usage: paramspi example.com"
	else
		python3 $HOME/tools/ParamSpider/paramspider.py --domain $1 --exclude woff,css,js,png,svg,jpg,txt --level high
	fi
}

# Now run gf on this to get xss, sqli related urls
spider() {
	if [[ -z $1 ]]; then
		echo "Usage: spider example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Starting Paramspider\e[0m\n";
		paramspi $1; cat output/$1.txt | grep $1 | anti-burl | awk '{print $4}' | tee paramspider-$root.txt
		rm -rf output/
		echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Starting hakrawler\e[0m\n";
		hak $1 | tee hakrawler-$root.txt
		echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Starting gospider \e[0m\n";
		gospi $1 | tee gospider-$root.txt
		echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Started gau\e[0m\n";
		gauq $1 | tee gau-$root.txt
		cat paramspider-$root.txt hakrawler-$root.txt gospider-$root.txt gau-$root.txt | sort -u | qsreplace FUZZ > spiderlistFuzz-$root.txt
		cat paramspider-$root.txt hakrawler-$root.txt gospider-$root.txt gau-$root.txt | sort -u > spiderlist-$root.txt
	fi
}

gospi() {
	if [[ -z $1 ]]; then
		echo "Usage: gospi example.com"
	else
		gospider -s https://$1 -c 10 -d 5 --other-source | grep -e "code-200" | awk '{print $5}'| grep $1 | grep "=" | qsreplace -a | anti-burl | awk '{print $4}'
	fi
}

hak() {
	if [[ -z $1 ]]; then
		echo "Usage: hak example.com"
	else
		hakrawler -url $1 -depth 3 -plain | grep $1 | grep "=" | qsreplace -a | anti-burl | awk '{print $4}'
	fi
}

gauq() {
	if [[ -z $1 ]]; then
		echo "Usage: gauq example.com"
	else
		gau $1 -subs | \
			grep $1 | \
			grep "=" | \
			qsreplace -a | \
			anti-burl | \
			awk '{print $4}'
	fi
}

sqli_hak() {
	if [[ -z $1 ]]; then
		echo "Usage: sqli_hak example.com"
	else
		hak $1 | egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | python3 $HOME/Tools/DSSS/dsss.py
	fi
}

sqli_gau() {
	if [[ -z $1 ]]; then
		echo "Usage: sqli_gau example.com"
	else
		gauq $1 | egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | python3 $HOME/Tools/DSSS/dsss.py
	fi
}

bxss_hak() {
	if [[ -z $1 ]]; then
		echo "Usage: bxss_hak example.com"
	else
		root=$(echo $1 | unfurl -u format "%S%r")
		hak $1 | egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | grep -Eo "(http|https)://[a-zA-Z0-9./?=_-]*" | dalfox pipe -b https://sag.xss.ht -o bxsshak-"$root"_result.txt
	fi
}

bxss_gau() {
	if [[ -z $1 ]]; then
		echo "Usage: bxss_gau example.com"
	else
		BLIND="https://sag.xss.ht"
		root=$(echo $1 | unfurl -u format "%S%r")
		gauq $1 | egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | grep -Eo "(http|https)://[a-zA-Z0-9./?=_-]*" | \
			dalfox pipe -b $BLIND -o bxssgau-"$root"_result.txt
	fi
}

bxss_go() {
	if [[ -z $1 ]]; then
		echo "Usage: bxss_go example.com"
	else
		BLIND="https://sag.xss.ht"
		root=$(echo $1 | unfurl -u format "%S%r")
		gospi $1 | egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | dalfox pipe -b $BLIND -o bxssgo-"$root"_result.txt
	fi
}

xss_all() {
	if [[ -z $1 ]]; then
		echo "Usage: xss_all spiderlist.txt"
	else
		BLIND="https://sag.xss.ht"
		cat $1 | egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | dalfox pipe -b $BLIND -o xss_all.txt
	fi
}

gfall() {
	if [[ -z $1 ]]; then
		echo "Usage: gfall spiderlist.txt"
	else
		root=$(echo $1 | unfurl -u format "%S%r")
		mkdir -p gf-"$root"_results
		cat $1 | gf redirect > gf-"$root"_results/redirect.txt
		cat $1 | gf ssrf > gf-"$root"_results/ssrf.txt
		cat $1 | gf rce > gf-"$root"_results/rce.txt
		cat $1 | gf idor > gf-"$root"_results/idor.txt
		cat $1 | gf sqli > gf-"$root"_results/sqli.txt
		cat $1 | gf lfi > gf-"$root"_results/lfi.txt
		cat $1 | gf ssti > gf-"$root"_results/ssti.txt
		cat $1 | gf debug_logic > gf-"$root"_results/debug_logic.txt
		cat $1 | gf interestingsubs > gf-"$root"_results/interestingsubs.txt
	fi
}

# Run this in jsscan meg output. Usage: gfsecrets
gfsecrets() {
	for i in `gf -list`; do [[ ${i} =~ "_secrets"* ]] && gf ${i}; done
}


send-to-burp() {
if [[ -z $1 ]]; then
	echo "Usage: send-to-burp spiderlist.txt"
else
	cat $1 | parallel -j 200 curl -L -o /dev/null {} -x 127.0.0.1:8082 -k -s
fi
}

url(){
	if [[ -z $1 ]]; then
		echo "Usage: url example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		gron "https://urlscan.io/api/v1/search/?q=domain:$domain"  | grep 'url' | gron --ungron | jq | tee allurl.txt
		gron "https://otx.alienvault.com/otxapi/indicator/hostname/url_list/$domain?limit=100&page=1" | grep "\burl\b" | gron --ungron | jq | grep '\"url\"' | awk -F "\"" '{print $4}' | tee -a allurl.txt
		cat allurl.txt | sort -u > url-$root.txt
		rm allurl.txt
	fi
}

urlall(){
	if [[ -z $1 ]]; then
		echo "Usage: url hosts.txt"
	else
		for target in $(cat $1);do
			domain=$(echo $target | unfurl -u domain)
			root=$(echo $target | unfurl -u format "%S%r")
			gron "https://urlscan.io/api/v1/search/?q=domain:$domain"  | grep 'url' | gron --ungron | jq | tee allurl.txt
			gron "https://otx.alienvault.com/otxapi/indicator/hostname/url_list/$domain?limit=100&page=1" | grep "\burl\b" | gron --ungron | jq | grep '\"url\"' | awk -F "\"" '{print $4}' | tee -a allurl.txt
			cat allurl.txt | sort -u >> url-$root.txt
			rm allurl.txt
		done
	fi
}

exploit(){
    if [[ -z $1 ]]; then
        echo "Usage: exploit example.com"
    else
        $HOME/tools/bugfinder/scripts/exploit.sh $1
    fi
}

alias dirsearch='$HOME/tools/dirsearch/dirsearch.py -e php,asp,js,aspx,jsp,py,txt,conf,config,bak,backup,swp,old,db,sql -t 300 -u'

tnotify(){
	# Follow this to find your token and chatid
	# https://medium.com/@ManHay_Hong/how-to-create-a-telegram-bot-and-send-messages-with-python-4cf314d9fa3e
	message=$1
	token="1107080140:AAFtwv9x85P8l6iox1WnC0baWBsbmA9dFKA"
	chatid="752772317"
	curl -s -X POST https://api.telegram.org/bot$token/sendMessage -d chat_id=$chatid -d text="$message" >/dev/null
}

nucleir() {
	local TPL="$HOME/nuclei-templates"

	[[ -z "${1}" ]] && { echo "-target/-l ?"; return; }
	[[ -z "${2}" ]] && { echo "Input target?"; return; }

	local T=""

	for i in `ls -1d ${TPL}/*/`; do
		if [[ ! "${i}" =~ (brute-force|examples|payloads) ]]; then
			T+="-t ${i} "
		fi
	done

	eval "nuclei -c 200 ${1} ${2} ${T} \
		-o \"$(basename $2)_nuclei-results.txt\""
}

fileup() {
#Upload file on file.io to download and share with ease

	[[ -z "${1}" ]] && { echo "Output zip filename ?"; return; }
	[[ -z "${2}" ]] && { echo "Path of dir?"; return; }
    zip -r $1.zip $2
    curl -F "file=@$1.zip" https://file.io/?expires=1w >> upload.txt
    rm $1.zip
    echo -e "\n Upload of data completed, Link is valid till 7 days, here is your link: $(cat upload.txt | cut -d '"' -f10)"
    rm upload.txt
}

vimall() {
    vimprev $(find . -type f)
}
