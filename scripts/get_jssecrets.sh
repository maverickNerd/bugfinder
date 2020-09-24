#Gather Secrets From Js Files
secret_js(){
	echo -e "\n\e[36m[\e[32m+\e[36m]\e[92m Started Finding Secrets in JSFiles\e[0m\n";
	interlace -tL $HOME/assets/$1/jsscript/all_jsscript -threads 5 -c "python3 $HOME/tools/SecretFinder/SecretFinder.py -i _target_ -o cli >> $HOME/assets/$1/jslinksecret.txt" -v
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }

secret_js $1
