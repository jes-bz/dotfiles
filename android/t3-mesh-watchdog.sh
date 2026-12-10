#!/bin/sh
# Restart T3 when its Meshnet listener stops answering, e.g. after NordVPN rebuilds tun0.

url="http://$1:3000/"
conf=/etc/android-host/supervisord.conf
fails=0
while sleep 30; do
    if curl -s -o /dev/null --max-time 5 "$url"; then
        fails=0
    else
        fails=$((fails + 1))
    fi
    if [ "$fails" -ge 3 ]; then
        echo "$(date -Is) $url unreachable for 90s, restarting t3"
        supervisorctl -c "$conf" restart t3
        fails=0
    fi
done
