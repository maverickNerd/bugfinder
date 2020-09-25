#Gather Secrets From Js Files
secret_js(){
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Started Finding Secrets in JSFiles\e[0m\n";
	python3 $HOME/tools/SecretFinder/SecretFinder.py -i $HOME/assets/$1/jsscript/all_jsscript -o cli | tee $HOME/assets/$1/jslinksecret.txt
    cat $HOME/assets/$1/subdomains/hosts | xargs -I %% bash -c 'python3 $HOME/tools/SecretFinder/SecretFinder.py -i %% -e -o cli' | tee $HOME/assets/$1/jssecret.txt
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }

secret_js $1
