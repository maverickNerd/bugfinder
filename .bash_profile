#Vhost Discovery
#Usage: vhost https://example.com wordlist.txt
vhost() {
	domain=$(echo $1 | unfurl -u domain)
	ffuf -mc all -c -u $1 -H "Host: FUZZ.$domain" -w $HOME/tools/wordlists/vhost.txt -ac -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -o result_vhost.txt -t 100
}

vhost1() {
	ffuf -mc all -c -u $1 -H "Host: FUZZ" -w $HOME/tools/wordlists/vhost.txt -ac -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -o result_vhost1.txt -t 100
}
#Content Discovery
# Usage: ffuzz https://example.com wordlist.txt
fuzz() {
	ffuf -c -w $2 -u $1/FUZZ -mc 200,204,301,302,307,401,403,500,405 -H "X-Forwarded-For: 127.0.0.1" -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -D -e '/',.txt,.db,.bak,js,php,bak,txt,asp,aspx,jsp,html,zip,jar,sql,json,old,gz,shtml,log,swp,yaml,yml,config,save,rsa,ppk -recursion -recursion-depth 2 -maxtime-job 300 -t 100 -ac
}	

#Usage: fuzzall hosts  wordlist.txt
fuzzall() {
	ffuf -c -w "$1:DOMAIN" -w $2 -u DOMAIN/FUZZ -mc 200,204,301,302,307,401,403,500,405 -H "X-Forwarded-For: 127.0.0.1" -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:72.0) Gecko/20100101 Firefox/72.0" -D -e '/',.txt,.db,.bak,js,php,bak,txt,asp,aspx,jsp,html,zip,jar,sql,json,old,gz,shtml,log,swp,yaml,yml,config,save,rsa,ppk -recursion -recursion-depth 2 -maxtime-job 300 -t 100 -ac
}
#Usage: startfuzz hosts.txt
startfuzz() {
	cat $1 | xargs -I {} python3 $HOME/tools/dirsearch/dirsearch.py -u {} -E
}

#Usage: blc hosts outfile
blc() {
	cat $1 | gau | egrep -iv ".(jpg|gif|css|png|woff|pdf|svg|js)" | burl | tee $2
}

#Usage: jsscan hosts outputdir
jsscan() {
	$HOME/github/jsscan/jsscan.sh -l $1 -esmw -o $2
}

# Custom Wordlist
#Usage: wordlist example.com outfilename
wordlist() {
	echo $1 | gau | wordlistgen -qv | sort -u > $2
}

# Custom Wordlist
#Usage: wordlist hosts outfilename
wordlisthosts() {
	cat $1 | gau -subs | wordlistgen -qv | sort -u > $2
}

# Usage: paramlist example.com outputfile
paramlist() { 
	echo $1 | gau | grep "?" | unfurl keys | sort -u | tee -a $2
}

# Usage: paramlist hosts outputfile
paramlisthosts() { 
	cat $1 | gau | grep "?" | unfurl keys | sort -u | tee -a $2
}

#Usage: arjun hosts
arjun() {
	echo $1 | gau | grep "?" | httpx -status-code -silent | grep "200" | cut -d " " -f1 | sort -u  | xargs -I %% python3 $HOME/tools/Arjun/arjun.py --urls %% --get -t 10 -f $HOME/tools/Arjun/db/params.txt
}

#Usage: paramspi https://example.com or paramspi example.com
paramspi() {
	python3 $HOME/tools/ParamSpider/paramspider.py --domain $1 --exclude woff,css,js,png,svg,jpg,txt --level high
}

#Usage: spider example.com outfile
# Now run gf on this to get xss, sqli related urls
spider() {
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Starting Paramspider\e[0m\n";	
	paramspi $1; cat output/$1.txt | grep $1 | tee $2-paramspider.txt
	rm -rf output/
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Starting hakrawler\e[0m\n";	
	hak $1 | qsreplace FUZZ | tee $2-hakrawler.txt
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Starting gospider \e[0m\n";
	gospi $1 | qsreplace FUZZ | tee $2-gospider.txt
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Started gau\e[0m\n";
	gauq $1 | qsreplace FUZZ | tee $2-gau.txt
	cat $2-paramspider.txt $2-hakrawler.txt $2-gospider.txt $2-gau.txt | sort -u > $2-allspider.txt
}

#Usage: gospi https://example.com
gospi() {
	gospider -s https://$1 -c 10 -d 5 --other-source --blacklist ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt)" | grep -e "code-200" | awk '{print $5}'| grep $1 | grep "=" | qsreplace -a
}

#Usage: hak https://example.com or hak example.com
hak() {
	hakrawler -url $1 -depth 3 -plain | grep $1 | grep "=" | egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | qsreplace -a
}

#Usage: gauq example.com
gauq() {
	gau $1 -subs | \
	grep "=" | \
	egrep -iv ".(jpg|jpeg|gif|css|tif|tiff|png|ttf|woff|woff2|ico|pdf|svg|txt|js)" | \
	qsreplace -a
}

sqli_hak() {
	hak $1 | python3 $HOME/Tools/DSSS/dsss.py
}

sqli_gau() {
	gauq $1 | python3 $HOME/Tools/DSSS/dsss.py
}

bxss_hak() {
	hak $1 | grep -Eo "(http|https)://[a-zA-Z0-9./?=_-]*" | dalfox pipe -b https://sag.xss.ht -o bxsshak_result.txt
}

bxss_gau() {
	BLIND="https://sag.xss.ht"
	gauq $1 | grep -Eo "(http|https)://[a-zA-Z0-9./?=_-]*" | \
	dalfox pipe -b $BLIND -o bxssgau_result.txt
}

bxss_go() {
	BLIND="https://sag.xss.ht"
	gospi $1 | dalfox pipe -b $BLIND -o bxssgo_result.txt
}
