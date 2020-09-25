#!/bin/sh

runSmuggler(){
    mkdir -p $HOME/assets/$1/smuggler
    cat $HOME/assets/$1/subdomains/host | python3 $HOME/tools/smuggler/smuggler.py -l $HOME/assets/$1/smuggler/
}

[[ -z "${1}" ]] && { echo "outdir name ?, , inside $HOME/assets/ dir"; exit; }
runSmuggler $1
