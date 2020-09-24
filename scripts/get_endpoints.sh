#Gather Endpoints From JsFiles
endpoint_js(){
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Started gathering Endpoints\e[0m\n";
	interlace -tL $HOME/assets/$1/jsscript/all_jsscript -threads 5 -c "echo 'Scanning _target_ Now' ; python3 $HOME/tools/LinkFinder/linkfinder.py -d -i _target_ -o cli >> $HOME/assets/$1/endpoints.txt" -v
}

#Gather JSFilesWordlist
wordlist_js(){
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Started Gathering Words From JsFiles-links For Wordlist.\e[0m\n";
	cat $HOME/assets/$1/jsscript/all_jsscript | xargs -I %% python3 $HOME/tools/getjswords.py %% >> $HOME/assets/$1/temp_jswordlist.txt
	cat $HOME/assets/$1/temp_jswordlist.txt | sort -u >> $HOME/assets/$1/jswordlist.txt
	rm $HOME/assets/$1/temp_jswordlist.txt
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
endpoint_js $1
wordlist_js $1
