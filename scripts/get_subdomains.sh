subdomain() {
        if [[ -z $1 ]]; then
                echo "get_subdomains.sh example.com"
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

    echo -e "[$GREEN+$RESET] Running altdns to mutate subdomains and resolving them.."
    altdns -i $HOME/assets/"$domain"/subdomains/all_subdomains -w "$HOME"/ReconPi/wordlists/words_permutation.txt -o $HOME/assets/"$domain"/subdomains/altdns_"$root".txt
    cat $HOME/assets/"$domain"/subdomains/altdns_"$root".txt | shuffledns -silent -d "$domain" -r $HOME/assets/"$domain"/subdomains/resolvers.txt >> $HOME/assets/"$domain"/subdomains/all_subdomains
    
    cat $HOME/assets/"$domain"/subdomains/all_subdomains | sort -u | "$HOME"/go/bin/shuffledns -silent -d "$domain" -r $HOME/assets/"$domain"/subdomains/resolvers.txt > $HOME/assets/"$domain"/subdomains/alive_subdomains
    rm -rf $HOME/assets/"$domain"/subdomains/*"$root".txt
    rm -rf $HOME/assets/"$domain"/subdomains/dnsdumpster_"$root".html
    mv $HOME/assets/"$domain"/subdomains/all_subdomains $HOME/assets/"$domain"/subdomains/subdomains

    echo -e "[$GREEN+$RESET] Getting alive hosts.."
    cat $HOME/assets/"$domain"/subdomains/alive_subdomains | "$HOME"/go/bin/httprobe -prefer-https | tee $HOME/assets/"$domain"/subdomains/hosts
    echo -e "[$GREEN+$RESET] Done."
    fi
}

[[ -z "${1}" ]] && { echo "Out dir name ?, inside $HOME/assets/ dir"; exit; }
subdomain $1
