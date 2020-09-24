# Stroing js files per domain in a jsscript dir and then all_jsscript can be used for other functions like get endpoints and wordlists as before, no need to change anything
gatherjsfiles(){
mkdir -p $HOME/assets/$2/jsscript
for url in $(cat $1)
do
    domain=$(echo $url | unfurl -u format "%d")
    echo "Running gau"
    echo $url | gau | grep -iE "\.js$" | sort -u | httpx -status-code -silent | grep '200' | awk '{print $1}' > $HOME/assets/$2/jsscript/"$domain".txt
    echo "Running waybackurls"
    echo $url | waybackurls | grep -iE "\.js$" | sort -u | httpx -status-code -silent | grep '200' | awk '{print $1}' >> $HOME/assets/$2/jsscript/"$domain".txt
    echo "Running subjs"
    echo $url | subjs | httpx -status-code -silent | grep '200' | awk '{print $1}' >> $HOME/assets/$2/jsscript/"$domain".txt
    echo "Running hakrawler"
    echo $url | hakrawler -js -plain -depth 2 -insecure | grep -iE "\.js$" | httpx -status-code -silent | grep '200' | awk '{print $1}' >> $HOME/assets/$2/jsscript/"$domain".txt
    sort -u -o $HOME/assets/$2/jsscript/"$domain".txt $HOME/assets/$2/jsscript/"$domain".txt
done
cat $HOME/assets/$2/jsscript/*.txt > $HOME/assets/$2/jsscript/all_jsscript
cat $HOME/assets/$2/jsscript/all_scripts > $HOME/tools/jsmon/targets/$2.txt
}

getjs_response(){
    mkdir -p $HOME/assets/$2/jsscript_response

for folder in $(ls $HOME/assets/$2/jsscript/*.txt)
do
    foldername=$(echo $folder | awk -F/ '{print $(NF-0)}' | unfurl format %S)
    mkdir -p $HOME/assets/$2/jsscript_response/$foldername
    for file in $(cat $folder)
    do
        filename=$(echo $file | awk -F/ '{print $(NF-0)}')
        python3 $HOME/tools/jsbeautify.py $file $HOME/assets/$2/jsscript_response/$foldername/$filename
    done
done
}

[[ -z "${1}" ]] && { echo "Input hostfile path ?"; exit; }
[[ -z "${2}" ]] && { echo "Output filename ?, , inside $HOME/assets/ dir"; exit; }

gatherjsfiles $1 $2
getjs_response $2
