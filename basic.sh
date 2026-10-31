read -p "Enter the alias of a host: " HOST

ssh $HOST sudo iptables -P INPUT ACCEPT
ssh $HOST sudo iptables -P FORWARD ACCEPT
ssh $HOST sudo iptables -P OUTPUT ACCEPT
ssh $HOST sudo iptables -F
ssh $HOST sudo iptables -X

ssh $HOST sudo iptables -A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT  
ssh $HOST sudo iptables -A INPUT -i lo -j ACCEPT  
ssh $HOST sudo iptables -A INPUT -p icmp -j ACCEPT  
ssh $HOST sudo iptables -A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT  
ssh $HOST sudo iptables -A FORWARD -p icmp -j ACCEPT  
ssh $HOST sudo iptables -A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
ssh $HOST sudo iptables -A INPUT -p udp --dport 51820 -m conntrack --ctstate NEW -j ACCEPT

ssh $HOST sudo iptables -P INPUT DROP
ssh $HOST sudo iptables -P FORWARD DROP

ssh $HOST sudo iptables -nvL
