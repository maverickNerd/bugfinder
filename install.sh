#!/bin/bash

: 'Set the main variables'
YELLOW="\033[133m"
GREEN="\033[032m"
RESET="\033[0m"

: 'Basic requirements'
basicRequirements() {
	echo -e "[$GREEN+$RESET] This script will install the required dependencies to run recon.sh, please stand by.."
	echo -e "[$GREEN+$RESET] It will take a while, go grab a cup of coffee :)"
	cd "$HOME" || return
	sleep 1
	echo -e "[$GREEN+$RESET] Getting the basics.."
	export LANGUAGE=en_US.UTF-8
	export LANG=en_US.UTF-8
	export LC_ALL=en_US.UTF-8
	sudo apt-get update -y
	sudo apt-get install git -y
    rm -rf $HOME/ReconPi
	git clone https://github.com/x1mdev/ReconPi.git
	sudo apt-get install -y --reinstall build-essential
	sudo apt install -y python3-pip
    sudo apt install -y file
	sudo apt-get install -y dnsutils
	sudo apt install -y lua5.1 alsa-utils libpq5
	sudo apt-get autoremove -y
	sudo apt clean
	echo -e "[$GREEN+$RESET] Stopping Docker service.."
	sudo systemctl disable docker.service
	sudo systemctl disable docker.socket
	echo -e "[$GREEN+$RESET] Creating directories.."
	mkdir -p "$HOME"/tools
	mkdir -p "$HOME"/go
	mkdir -p "$HOME"/go/src
	mkdir -p "$HOME"/go/bin
	mkdir -p "$HOME"/go/pkg
	sudo chmod u+w .
	echo -e "[$GREEN+$RESET] Installing bugfinder and Configuring Environment .."
    if [ -e "$HOME"/tools/bugfinder ]; then
        echo -e "[$GREEN+$RESET] Already installed."
    else
        cd $HOME/tools || return
        git clone https://github.com/maverickNerd/bugfinder.git
        sudo mv ~/.bash_profile ~/.bash_profile.orig
        sudo cp $HOME/tools/bugfinder/.bash_profile ~/.bash_profile
        pip3 install -r $HOME/tools/bugfinder/cwff/requirements.txt
        sudo cp $HOME/tools/bugfinder/.gitconfig ~/.gitconfig
        sudo cp $HOME/tools/bugfinder/.git-credentials ~/.git-credentials
        sudo cp $HOME/tools/bugfinder/.bashrc ~/.bashrc
        sudo cp -r $HOME/tools/bugfinder/.vim ~/.vim
        sudo cp $HOME/tools/bugfinder/.vimrc ~/.vimrc
        sudo cp $HOME/tools/bugfinder/vimprev /usr/bin/vimprev
        chmod +x /usr/bin/vimprev
        mkdir -p $HOME/.vim/bundle
        cd $HOME/.vim/bundle
        git clone git://github.com/VundleVim/Vundle.vim.git
    fi
    echo -e "[$GREEN+$RESET] Done."
}

: 'Golang initials'
golangInstall() {
	echo -e "[$GREEN+$RESET] Installing and setting up Go.."

	if [[ $(go version | grep -o '1.14') == 1.14 ]]; then
		echo -e "[$GREEN+$RESET] Go is already installed, skipping installation"
	else
		cd "$HOME"/tools || return
		git clone https://github.com/udhos/update-golang
		cd "$HOME"/tools/update-golang || return
		sudo bash update-golang.sh
		sudo cp /usr/local/go/bin/go /usr/bin/ 
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Adding recon alias & Golang to "$HOME"/.bashrc.."
	sleep 1
	configfile="$HOME"/.bashrc

	if [ "$(cat "$configfile" | grep '^export GOPATH=')" == "" ]; then
		echo export GOPATH='$HOME'/go >>"$HOME"/.bashrc
	fi

	if [ "$(echo $PATH | grep $GOPATH)" == "" ]; then
		echo export PATH='$PATH:$GOPATH'/bin >>"$HOME"/.bashrc
	fi

	if [ "$(cat "$configfile" | grep '^alias recon=')" == "" ]; then
		echo "alias recon=$HOME/ReconPi/recon.sh" >>"$HOME"/.bashrc
	fi

	source "$HOME"/.bashrc

	cd "$HOME" || return
	echo -e "[$GREEN+$RESET] Golang has been configured."
}

: 'Golang tools'
golangTools() {
	echo -e "[$GREEN+$RESET] Installing subfinder.."
	GO111MODULE=on go get -u -v github.com/projectdiscovery/v2/subfinder/cmd/subfinder
    echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing subjack.."
	go get -u -v github.com/haccer/subjack
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing aquatone.."
	go get -u -v github.com/michenriksen/aquatone
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing httprobe.."
	go get -u -v github.com/tomnomnom/httprobe
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing assetfinder.."
	go get -u -v github.com/tomnomnom/assetfinder
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing meg.."
	go get -u -v github.com/tomnomnom/meg
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing tojson.."
	go get -u -v github.com/tomnomnom/hacks/tojson
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing unfurl.."
	go get -u -v github.com/tomnomnom/unfurl
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing gf.."
	go get -u -v github.com/tomnomnom/gf
    mkdir -p ~/.gf
	echo 'source $GOPATH/src/github.com/tomnomnom/gf/gf-completion.bash' >> ~/.bashrc
	cp $GOPATH/src/github.com/tomnomnom/gf/examples/*.json ~/.gf
	cd "$HOME"/tools/ || return
	git clone https://github.com/1ndianl33t/Gf-Patterns
	git clone https://github.com/dwisiswant0/gf-secrets
	cp "$HOME"/tools/Gf-Patterns/*.json ~/.gf
	cp "$HOME"/tools/gf-secrets/.gf/*.json ~/.gf
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing anew.."
	go get -u -v github.com/tomnomnom/anew
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing qsreplace.."
	go get -u -v github.com/tomnomnom/qsreplace
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing ffuf (Fast web fuzzer).."
	go get -u -v github.com/ffuf/ffuf
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing gobuster.."
	go get -u -v github.com/OJ/gobuster
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing Amass.."
	GO111MODULE=on go get -v github.com/OWASP/Amass/v3/...
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing getJS.."
	go get -u -v github.com/003random/getJS
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing getallURL.."
	go get -u -v github.com/lc/gau
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing shuffledns.."
	GO111MODULE=on go get -u -v github.com/projectdiscovery/shuffledns/cmd/shuffledns
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing dalfox.."
	GO111MODULE=on go get -u -v github.com/hahwul/dalfox
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing dnsprobe.."
	GO111MODULE=on go get -u -v github.com/projectdiscovery/dnsprobe
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing nuclei.."
	GO111MODULE=on go get -u -v github.com/projectdiscovery/nuclei/v2/cmd/nuclei
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing cf-check"
	go get -u github.com/dwisiswant0/cf-check
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing dalfox"
	GO111MODULE=on go get -u -v github.com/hahwul/dalfox
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing hakrawler"
	go get -u -v github.com/hakluke/hakrawler
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing naabu"
	GO111MODULE=on go get -u -v github.com/projectdiscovery/naabu/v2/cmd/naabu
    echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing chaos"
	GO111MODULE=on go get -u github.com/projectdiscovery/chaos-client/cmd/chaos
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing httpx"
	GO111MODULE=on go get -u -v github.com/projectdiscovery/httpx/cmd/httpx
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing Gospider"
	go get -u github.com/jaeles-project/gospider
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing concurl"
	go get -u github.com/tomnomnom/concurl
	echo -e "[$GREEN+$RESET] Done."
	
	echo -e "[$GREEN+$RESET] Installing burl"
	go get github.com/tomnomnom/burl
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing anti-burl"
	go get github.com/tomnomnom/hacks/anti-burl
	echo -e "[$GREEN+$RESET] Done."
	
	echo -e "[$GREEN+$RESET] Installing waybackurls"
	go get github.com/tomnomnom/waybackurls
	echo -e "[$GREEN+$RESET] Done."
	
	echo -e "[$GREEN+$RESET] Installing subjs"
	GO111MODULE=on go get -u -v github.com/lc/subjs
	echo -e "[$GREEN+$RESET] Done."
	
	echo -e "[$GREEN+$RESET] Installing hakcheckurl"
	go get github.com/hakluke/hakcheckurl
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing wordlistgen"
	go get -u github.com/ameenmaali/wordlistgen
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing gron"
	go get -u github.com/tomnomnom/gron
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing gron"
	go get github.com/tomnomnom/hacks/tok
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing slackcat"
	go get github.com/dwisiswant0/slackcat
	echo -e "[$GREEN+$RESET] Done."

    echo -e "[$GREEN+$RESET] Installing urlprobe"
    go get -u github.com/1ndianl33t/urlprobe
	echo -e "[$GREEN+$RESET] Done."

    echo -e "[$GREEN+$RESET] Installing crobat"
	go get github.com/cgboal/sonarsearch/crobat
	echo -e "[$GREEN+$RESET] Done."
    
    echo -e "[$GREEN+$RESET] Installing teleman"
	go get github.com/balook/teleman
	echo -e "[$GREEN+$RESET] Done."
}

: 'Additional tools'
additionalTools() {
	echo -e "[$GREEN+$RESET] Installing massdns.."
	if [ -e /usr/local/bin/massdns ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/blechschmidt/massdns.git
		cd "$HOME"/tools/massdns || return
		echo -e "[$GREEN+$RESET] Running make command for massdns.."
		make -j
		sudo cp "$HOME"/tools/massdns/bin/massdns /usr/local/bin/
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing nuclei-templates.."
	nuclei -update-templates
    if [ -e "$HOME"/tools/nuclei-templates ]; then
        echo -e "[$GREEN+$RESET] Already installed."
    else
        cd "$HOME"/tools/ || return
        git clone https://github.com/projectdiscovery/nuclei-templates.git
	fi
    echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing jq.."
	sudo apt install -y jq
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing Chromium browser.."
	sudo apt install -y chromium-browser
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing masscan.."
	if [ -e /usr/local/bin/masscan ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/robertdavidgraham/masscan
		cd "$HOME"/tools/masscan || return
		make -j
		sudo cp bin/masscan /usr/local/bin/masscan
		sudo apt install libpcap-dev -y
		cd "$HOME"/tools/ || return
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing Corsy (CORS Misconfiguration Scanner).."
	if [ -e "$HOME"/tools/Corsy/corsy.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/s0md3v/Corsy.git
		cd "$HOME"/tools/Corsy || return
		sudo pip3 install -r requirements.txt
		cd "$HOME"/tools/ || return
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing dirsearch.."
	if [ -e "$HOME"/tools/dirsearch/dirsearch.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/maurosoria/dirsearch.git
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing Arjun (HTTP parameter discovery suite).."
	if [ -e "$HOME"/tools/Arjun/arjun.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/s0md3v/Arjun.git
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing Parth (Vulnerable Parameter Scanner).."
	if [ -e "$HOME"/tools/Parth/parth.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/s0md3v/Parth.git
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing Dnsgen .."
	if [ -e "$HOME"/tools/dnsgen/setup.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/ProjectAnte/dnsgen
		cd "$HOME"/tools/dnsgen || return
		pip3 install -r requirements.txt --user
		sudo python3 setup.py install
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing sublert.."
	if [ -e "$HOME"/tools/sublert/sublert.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/yassineaboukir/sublert.git
		cd "$HOME"/tools/sublert || return
		sudo apt-get install -y libpq-dev dnspython psycopg2 tld termcolor
		pip3 install -r requirements.txt --user
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing findomain.."
	arch=`uname -m`
	if [ -e "$HOME"/tools/findomain ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	elif [[ "$arch" == "x86_64" ]]; then
		wget https://github.com/Edu4rdSHL/findomain/releases/latest/download/findomain-linux -O "$HOME"/tools/findomain
		chmod +x "$HOME"/tools/findomain
		sudo cp "$HOME"/tools/findomain /usr/local/bin
		echo -e "[$GREEN+$RESET] Done."
	else
		wget https://github.com/Edu4rdSHL/findomain/releases/latest/download/findomain-aarch64 -O "$HOME"/tools/findomain
		chmod +x "$HOME"/tools/findomain
		sudo cp "$HOME"/tools/findomain /usr/local/bin
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing github-subdomains.py.."
	if [ -e "$HOME"/tools/github-subdomains.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		pip3 install colored
		wget https://raw.githubusercontent.com/gwen001/github-search/master/github-subdomains.py
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing LinkFinder.."
	# needs check
	if [ -e "$HOME"/tools/LinkFinder/linkfinder.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/GerbenJavado/LinkFinder.git
		cd "$HOME"/tools/LinkFinder || return
		pip3 install -r requirements.txt --user
		sudo python3 setup.py install
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing bass.."
	# needs check
	if [ -e "$HOME"/tools/bass/bass.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/Abss0x7tbh/bass.git
		cd "$HOME"/tools/bass || return
		sudo pip3 install tldextract
		pip3 install -r requirements.txt --user
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing interlace.."
	if [ -e /usr/local/bin/interlace ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/codingo/Interlace.git
		cd "$HOME"/tools/Interlace || return
		sudo pip3 install -r requirements.txt
		sudo python3 setup.py install
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing nmap.."
	sudo apt-get install -y nmap
	wget https://raw.githubusercontent.com/vulnersCom/nmap-vulners/master/vulners.nse -O /usr/share/nmap/scripts/vulners.nse && nmap --script-updatedb
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing SecLists.."
	if [ -e "$HOME"/tools/Seclists/Discovery ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/danielmiessler/SecLists.git
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing naabu2nmap wrapper script.."
	if [ -e "$HOME"/tools/naabu2nmap.sh ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		wget https://raw.githubusercontent.com/maverickNerd/naabu/master/scripts/naabu2nmap.sh -O "$HOME"/tools/naabu2nmap.sh
		chmod +x "$HOME"/tools/naabu2nmap.sh
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing Altdns.."
	pip3 install py-altdns
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing DSSS.."
	if [ -e "$HOME"/tools/DSSS ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		git clone https://github.com/dwisiswant0/DSSS.git
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing SecretFinder.."
	if [ -e "$HOME"/tools/SecretFinder ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd "$HOME"/tools/ || return
		git clone https://github.com/m4ll0k/SecretFinder.git
		cd "$HOME"/tools/SecretFinder || return
		sudo pip3 install -r requirements.txt
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing getjswords .."
	if [ -e "$HOME"/tools/getjswords.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		wget https://raw.githubusercontent.com/m4ll0k/Bug-Bounty-Toolz/master/getjswords.py
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing jsbeautify.py .."
	if [ -e "$HOME"/tools/jsbeautify.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		wget https://raw.githubusercontent.com/m4ll0k/Bug-Bounty-Toolz/master/jsbeautify.py
		echo -e "[$GREEN+$RESET] Done."
	fi
	
	echo -e "[$GREEN+$RESET] Installing jsbeautify.py .."
	if [ -e "$HOME"/tools/ssrf.py ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		wget https://raw.githubusercontent.com/m4ll0k/Bug-Bounty-Toolz/master/ssrf.py
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing ParamSpider .."
	if [ -e "$HOME"/tools/ParamSpider ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/devanshbatham/ParamSpider
		cd $HOME/tools/ParamSpider || return
		pip3 install -r requirements.txt
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing OpenRedireX .."
	if [ -e "$HOME"/tools/OpenRedireX ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/devanshbatham/OpenRedireX
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing jsscan .."
	if [ -e "$HOME"/tools/jsscan ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/maverickNerd/jsscan.git
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing automateAll .."
	if [ -e "$HOME"/tools/automateAll ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/maverickNerd/automateAll.git
		echo -e "[$GREEN+$RESET] Done."
	fi

    echo -e "[$GREEN+$RESET] Installing continuous-nuclei.."
	if [ -e "$HOME"/tools/continuous-nuclei ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/maverickNerd/continuous-nuclei.git
		echo -e "[$GREEN+$RESET] Done."
	fi

    echo -e "[$GREEN+$RESET] Jsmon.."
	if [ -e "$HOME"/tools/jsmon ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/maverickNerd/jsmon.git
        python3 $HOME/tools/jsmon/setup.py install
		echo -e "[$GREEN+$RESET] Done."
	fi

    echo -e "[$GREEN+$RESET] Installing Eyewitness.."
	cd "$HOME"/tools/ || return
	git clone https://github.com/FortyNorthSecurity/EyeWitness.git
	sudo bash "$HOME"/tools/EyeWitness/Python/setup/setup.sh
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing wordlists .."
	if [ -e "$HOME"/tools/wordlists ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/maverickNerd/wordlists.git
		echo -e "[$GREEN+$RESET] Done."
	fi
	
	echo -e "[$GREEN+$RESET] Installing ffufplus .."
	if [ -e "$HOME"/tools/ffufplus ]; then
		echo -e "[$GREEN+$RESET] Already installed."
	else
		cd $HOME/tools || return
		git clone https://github.com/dark-warlord14/ffufplus.git
		echo -e "[$GREEN+$RESET] Done."
	fi

	echo -e "[$GREEN+$RESET] Installing broken-link-checker .."
	sudo apt install -y npm
	sudo npm install broken-link-checker -g
	echo -e "[$GREEN+$RESET] Done."

	echo -e "[$GREEN+$RESET] Installing Eyewitness.."
	cd "$HOME"/tools/ || return
	git clone https://github.com/FortyNorthSecurity/EyeWitness.git
	sudo bash "$HOME"/tools/EyeWitness/Python/setup/setup.sh
	echo -e "[$GREEN+$RESET] Done."
	
    echo -e "[$GREEN+$RESET] Installing Some Configs .."
	cd $HOME/ReconPi/configs || return
	wget https://gist.githubusercontent.com/maverickNerd/b4b4e5f643bd146b01093bb5ed0d649f/raw/4de8c107084b13a5d4196fc729574661e83fe5b0/token.txt -O tokens.txt
	wget https://gist.githubusercontent.com/maverickNerd/2d0de5d547a266be039deff5686eca03/raw/a0f20fca6c58a99c3708d65c1004d2f589534b7d/Amass%2520config.ini -O config.ini
	wget https://gist.githubusercontent.com/maverickNerd/c9a008908260ed3104fa3cf3af641571/raw/73974ca04cc069a6e5b6f1c0390f3ab3455734fb/Subfinder%2520config.yaml -O config.yaml
	echo -e "[$GREEN+$RESET] Done."
    echo -e "[$GREEN+$RESET] Installing Brutespray .."
    apt-get install brutespray
	echo -e "[$GREEN+$RESET] Done."
    echo -e "[$GREEN+$RESET] Installing Smuggler .."
	cd "$HOME"/tools/ || return
	git clone https://github.com/defparam/smuggler.git
    echo -e "[$GREEN+$RESET] Done."
}

: 'Dashboard setup'
setupDashboard() {
	echo -e "[$GREEN+$RESET] Installing Nginx.."
	sudo apt-get install -y nginx
	sudo nginx -t
	echo -e "[$GREEN+$RESET] Done."
	cd /var/www/html/ || return
	sudo chmod -R 755 .
	# setup index.html??
}

: 'Finalize'
finalizeSetup() {
	echo -e "[$GREEN+$RESET] Finishing up.."
	source ~/.bashrc || return
	source ~/.bash_profile || return
    vim +PluginInstall +qall
	echo -e "[$GREEN+$RESET] Installation script finished! "
}

: 'Execute the main functions'
basicRequirements
golangInstall
golangTools
additionalTools
setupDashboard
finalizeSetup
