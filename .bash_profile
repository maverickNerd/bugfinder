#Vhost Discovery
vhost() {
	if [[ -z $1 ]]; then
		echo "Usage: vhost https://example.com"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		ffuf -mc all -c -u $1 -H "Host: FUZZ.$domain" -w $HOME/tools/wordlists/vhost.txt -ac -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -t 100 | tee vhost-$root.txt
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
		ffuf -c -w $2 -u $1 -mc 200,204,301,302,307,401,403,500,405 -H "X-Forwarded-For: 127.0.0.1" -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -e '/',~,.txt,.db,.bak,.js,.php,.bak,.txt,.asp,.aspx,.jsp,.html,.zip,.jar,.sql,.json,.old,.gz,.shtml,.log,.swp,.yaml,.yml,.config,.save,.rsa,.ppk -recursion -recursion-depth 2 -maxtime-job 500 -t 100 -ac -o fuzz.temp
		cat fuzz.temp | jq '[.results[]|{status: .status, length: .length, url: .url}]' | grep -oP "status\":\s(\d{3})|length\":\s(\d{1,7})|url\":\s\"(http[s]?:\/\/.*?)\"" | paste -d' ' - - - | awk '{print $2" "$4" "$6}' | sed 's/\"//g' > fuzz-$root.txt
	fi
}

fuzzall() {
	if [[ -z $1 ]]; then
		echo "Usage: fuzzall hosts.txt wordlist"
	else
		ffuf -c -w "$1:DOMAIN" -w $2 -u DOMAIN/FUZZ -mc 200,204,301,302,307,401,403,500,405 -H "X-Forwarded-For: 127.0.0.1" -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -e '/',~,.txt,.db,.bak,.js,.php,.bak,.txt,.asp,.aspx,.jsp,.html,.zip,.jar,.sql,.json,.old,.gz,.shtml,.log,.swp,.yaml,.yml,.config,.save,.rsa,.ppk -recursion -recursion-depth 2 -maxtime-job 500 -t 100 -o fuzzall.temp
		cat fuzzall.temp | jq '[.results[]|{status: .status, length: .length, url: .url}]' | grep -oP "status\":\s(\d{3})|length\":\s(\d{1,7})|url\":\s\"(http[s]?:\/\/.*?)\"" | paste -d' ' - - - | awk '{print $2" "$4" "$6}' | sed 's/\"//g' > fuzz_all.txt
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
		echo "Usage: jsscan hosts.txt outfile.txt"
	else
		$HOME/tools/jsscan/jsscan.sh -l $1 -esmw -o $2
	fi
}

# Custom Wordlist
wordlist() {
	if [[ -z $1 ]]; then
		echo "Usage: wordlist example.com spiderlist"
	else
		domain=$(echo $1 | unfurl -u domain)
		root=$(echo $1 | unfurl -u format "%S%r")
		echo $domain | gau | wordlistgen -qv | sort -u > wordlistgen-$root.txt
		cat $2 | unfurl paths | tok | sort -u > unfurl_wordlist-$root.txt
		if ! [ -e cwff_wordlist-$root ]; then
			python3 $HOME/tools/bugfinder/cwff/cwff.py $domain --subdomains --recursive --connected-websites --juicy-files --use-filter-model -o cwff_wordlist-$root
		fi
		cat wordlistgen-$root.txt unfurl_wordlist-$root.txt cwff_wordlist-$root/endpoints.txt | sort -u > wordlist-$root.txt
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

alias dirsearch='$HOME/tools/dirsearch/dirsearch.py -e php,asp,js,aspx,jsp,py,txt,conf,config,bak,backup,swp,old,db,sql -t 300 -u'

tnotify(){
	# Follow this to find your token and chatid
	# https://medium.com/@ManHay_Hong/how-to-create-a-telegram-bot-and-send-messages-with-python-4cf314d9fa3e
	message=$1
	token="1107080140:AAFtwv9x85P8l6iox1WnC0baWBsbmA9dFKA"
	chatid="752772317"
	curl -s -X POST https://api.telegram.org/bot$token/sendMessage -d chat_id=$chatid -d text="$message" >/dev/null
}
