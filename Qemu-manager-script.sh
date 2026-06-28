#!/bin/bash

mkdir -p machines
mkdir -p disks

clear

while true; do
echo "=================================="
echo "        SAFE QEMU MANAGER"
echo "=================================="
echo
echo "1. Install QEMU + noVNC"
echo "2. Create Virtual Machine"
echo "3. Start Machine"
echo "4. Stop Machine"
echo "5. Delete Machine"
echo "6. List Machines"
echo "0. Exit"
echo
read -p "Select Option: " OPTION

case $OPTION in

1) echo "Installing safe dependencies..."
   
   sudo apt update -y
   sudo apt install -y qemu-system-x86 qemu-utils novnc websockify wget curl
   
   echo "Installation completed safely."
   read -p "Press Enter..."
   ;;

2) read -p "Enter Machine Number: " NUM
   
   if [ -f "machines/$NUM.conf" ]; then
   echo "ERROR: Number already exists."
   read -p "Press Enter..."
   continue
   fi
   
   read -p "Machine Name: " NAME
   read -p "RAM (MB): " RAM
   read -p "Disk (GB): " DISK
   read -p "CPU Cores: " CPU
   read -p "VNC Display Number: " VNC
   
   safety checks
   
   if [ "$RAM" -lt 256 ]; then RAM=256; fi
   if [ "$DISK" -lt 5 ]; then DISK=5; fi
   if [ "$CPU" -lt 1 ]; then CPU=1; fi
   
   echo "Creating disk safely..."
   qemu-img create -f qcow2 disks/$NUM.qcow2 ${DISK}G >/dev/null 2>&1
   
   cat > machines/$NUM.conf << EOF
   NAME=$NAME
   RAM=$RAM
   DISK=$DISK
   CPU=$CPU
   VNC=$VNC
   EOF
   
   echo "Machine created successfully."
   read -p "Press Enter..."
   ;;

3) read -p "Enter Machine Number: " NUM
   
   if [ ! -f "machines/$NUM.conf" ]; then
   echo "Machine not found."
   read -p "Press Enter..."
   continue
   fi
   
   source machines/$NUM.conf
   
   if [ ! -f "disks/$NUM.qcow2" ]; then
   echo "ERROR: Disk missing. Cannot start VM."
   read -p "Press Enter..."
   continue
   fi
   
   echo "Starting VM: $NAME"
   echo "Access VNC: :$VNC"
   
   qemu-system-x86_64 
   -m $RAM 
   -smp $CPU 
   -drive file=disks/$NUM.qcow2,format=qcow2 
   -vnc :$VNC 
   -boot d &
   
   read -p "Press Enter..."
   ;;

4) read -p "Enter Machine Number: " NUM
   
   pkill -f "qemu.*$NUM"
   
   echo "Machine stopped safely."
   read -p "Press Enter..."
   ;;

5) read -p "Enter Machine Number: " NUM
   
   rm -f machines/$NUM.conf
   rm -f disks/$NUM.qcow2
   
   echo "Machine deleted safely."
   read -p "Press Enter..."
   ;;

6) echo "Available Machines:"
   ls machines 2>/dev/null | sed 's/.conf//'
   read -p "Press Enter..."
   ;;

7) exit 0
   ;;

*)
echo "Invalid option"
sleep 1
;;
esac

clear
done
