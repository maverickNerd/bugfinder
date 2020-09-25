#!/bin/sh

runSmuggler(){
    mkdir -p $HOME/assets/$1/smuggler
    cat $HOME/assets/$1/subdomains/hosts | python3 $HOME/tools/smuggler/smuggler.py -l $HOME/assets/$1/smuggler/smuggler.txt
}

runSmuggler $1
