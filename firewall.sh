#!/bin/bash
# You are NOT allowed to change the files' names!
config="config.txt"
rulesV4="rulesV4"
rulesV6="rulesV6"

function firewall() {
    if [ "$EUID" -ne 0 ];then
        printf "Please run as root.\n"
        exit 1
    fi
    if [ "$1" = "-config"  ]; then
        # Configure adblock rules based on domain names and IPs of $config file.
        # Write your code here...

        while IFS= read -r domain; do
            for ip in $(nslookup "$domain" | awk '/^Address:/{print $2 }' | tail -n +2); do
                if [[ "$ip" == *":"* ]]; then
                    ip6tables -A INPUT -s "$ip" -j REJECT
                else 
                    iptables -A INPUT -s "$ip" -j REJECT
                fi
            done
        done < $config
        true
        
    elif [ "$1" = "-save"  ]; then
        # Save rules to $rulesV4/$rulesV6 files.
        # Write your code here...
        iptables-save > "$rulesV4"
        ip6tables-save > "$rulesV6"

        true
        
    elif [ "$1" = "-load"  ]; then
        # Load rules from $rulesV4/$rulesV6 files.
        # Write your code here...
        [ -f "$rulesV4" ] && iptables-restore < "$rulesV4"
        [ -f "$rulesV6" ] && ip6tables-restore < "$rulesV6"
        true

        
    elif [ "$1" = "-reset"  ]; then
        # Reset IPv4/IPv6 rules to default settings (i.e. accept all).
        # Write your code here...
        # IPv4
        iptables -P INPUT ACCEPT
        iptables -F
        iptables -X
        
        # IPv6
        ip6tables -P INPUT ACCEPT
        ip6tables -F
        ip6tables -X
        true

        
    elif [ "$1" = "-list"  ]; then
        # List IPv4/IPv6 current rules.
        # Write your code here...
        # List IPv4/IPv6 current rules.
        echo "IPv4 Rules:"
        iptables -L -n
        echo ""
        echo "IPv6 Rules:"
        ip6tables -L -n
        true
        
    elif [ "$1" = "-help"  ]; then
        printf "This script is responsible for creating a simple firewall mechanism. It rejects connections from specific domain names or IP addresses using iptables/ip6tables.\n\n"
        printf "Usage: $0  [OPTION]\n\n"
        printf "Options:\n\n"
        printf "  -config\t  Configure adblock rules based on the domain names and IPs of '$config' file.\n"
        printf "  -save\t\t  Save rules to '$rulesV4' and '$rulesV6'  files.\n"
        printf "  -load\t\t  Load rules from '$rulesV4' and '$rulesV6' files.\n"
        printf "  -list\t\t  List current rules for IPv4 and IPv6.\n"
        printf "  -reset\t  Reset rules to default settings (i.e. accept all).\n"
        printf "  -help\t\t  Display this help and exit.\n"
        exit 0
    else
        printf "Wrong argument. Exiting...\n"
        exit 1
    fi
}

firewall $1
exit 0