single_domain(){
mkdir -p $HOME/assets/$1/subdomains
echo "$1" >> $HOME/assets/$1/subdomains/subdomains
echo "$1" >> $HOME/assets/$1/subdomains/alive_subdomains
cat $HOME/assets/$1/subdomains/subdomains | httpx -silent > $HOME/assets/$1/subdomains/hosts
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
single_domain $1
