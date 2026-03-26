#!/bin/bash
# Motorcomm Networks Interface Card driver install

drv_base=yt6801
drv_file=yt6801.ko
dir_cur=`pwd`
KDST=/lib/modules/`uname -r`/kernel/drivers/net/ethernet/motorcomm/
mod_inuse=`lsmod | grep -i yt6 | head -n 1 | cut -d ' ' -f 1`

. dkms.conf

drv_name="$PACKAGE_NAME-$PACKAGE_VERSION"
drv_name=`echo $drv_name | tr A-Z a-z`

if [ $# -gt 0 ]
then
	if [[ "clean" == "$1" ]]
	then
		echo "Uninstall Motorcomm NIC driver..."
		sudo rm ${KDST}$drv_file > /dev/null 2>&1
		make clean
		echo "Done"
		exit 0
	fi
	echo "Do nothing and quit"
	exit 1
fi

if [[ -f $KDST$drv_file ]]
then
	echo "Driver has been installed before, press 'y' to continue and other to quit..."
	read -rsN1 key
	if [[ "$key" != "y" ]]
	then
		exit 0
	fi
fi

if [[ ! -f $drv_file ]]
then
	echo "No driver file,try make it	and pls wait..."
	make
	if [[ -f $drv_file ]]
	then
		echo "Signing driver"
		SIGN_FILE="/usr/lib/linux-kbuild-$(uname -r | cut -d - -f1)/scripts/sign-file"
		sudo $SIGN_FILE sha256 \
    /var/lib/dkms/mok.key \
    /var/lib/dkms/mok.pub \
    ./yt6801.ko
		echo "Successful make and install now (sudo)..."; echo
		sudo make install
		if [[ $? -ne 0 ]]
		then
			echo "Failed to install driver"
			exit 1
		else
			echo Done.
		fi
	else
		echo Fail to make and pls check manually.
		exit 1
	fi
else
	echo "Driver file exists,install... (root)";echo
	sudo make install
	if [[ $? -ne 0 ]]
	then
		echo "Failed to install driver"
	else
		echo "Done"
	fi
fi

echo "Executing depmod..."
sudo depmod

if [[ "$mod_inuse" == "" ]]
then
	echo "Loading module..."
	sudo modprobe $drv_base
else
	echo "Unloading module..."
	sudo modprobe -r $drv_base
	echo "Loading module..."
	sudo modprobe $drv_base
fi

echo "Done"
