# NetWatch NOC, stage 1: hAP Lite as the lab gateway
# Source: export of the working router, RB941-2nD, RouterOS 7.25.2, 2026-12-30.
# Updated 2026-12-31: WAN moved from wlan1 to ether1. These lines were written
#   from the settings shown in WinBox, not from a new export.
# Removed: serial number, software ID, Wi-Fi name and time zone.
# Not tested: importing this edited copy into another router.
#
# Before use:
#   1. Back up the router, then reset it with "No Default Configuration".
#   2. Connect the home router to ether1. wlan1 is disabled; replace
#      <WIFI_SSID> and <WIFI_PASSWORD> only if you want Wi-Fi as WAN instead.
#   3. Set your own admin password. This file does not contain one.
#   4. Connect the laptop to ether2. Never connect the home router to
#      ether2-ether4: the DHCP server below would answer home devices.

/interface list
add name=MGMT
add name=WAN
/ip neighbor discovery-settings
set discover-interface-list=MGMT
/ipv6 settings
set disable-ipv6=yes
/interface wireless security-profiles
set [ find default=yes ] supplicant-identity=MikroTik
add authentication-types=wpa2-psk mode=dynamic-keys name=HOME \
    supplicant-identity="" wpa2-pre-shared-key="<WIFI_PASSWORD>"
/ip dhcp-server network
add address=10.77.10.0/24 dns-server=10.77.10.1 gateway=10.77.10.1
/ip pool
add name=LAN-POOL ranges=10.77.10.100-10.77.10.200
/system identity
set name=NetWatch-hAP
/tool mac-server mac-winbox
set allowed-interface-list=MGMT
/interface bridge
add name=bridge-lan
/interface wireless
set [ find default-name=wlan1 ] band=2ghz-b/g/n disabled=yes security-profile=\
    HOME ssid="<WIFI_SSID>"
/interface list member
add interface=bridge-lan list=MGMT
add interface=ether1 list=WAN
add interface=wlan1 list=WAN
/ip address
add address=10.77.10.1/24 interface=bridge-lan network=10.77.10.0
/ip dhcp-client
add disabled=yes interface=wlan1 name=client1
add interface=ether1 name=client2
/ip dhcp-server
add address-pool=LAN-POOL interface=bridge-lan name=DHCP-LAN
/ip dns
set allow-remote-requests=yes
/ip firewall filter
add action=accept chain=input comment="Allow replies to router" \
    connection-state=established,related
add action=drop chain=input comment="Drop invalid to router" \
    connection-state=invalid
add action=drop chain=input comment="Block WAN to router" \
    in-interface-list=WAN
add action=accept chain=forward comment="Allow replies through router" \
    connection-state=established,related
add action=drop chain=forward comment="Drop invalid through router" \
    connection-state=invalid
add action=drop chain=forward comment="Block WAN to LAN" \
    connection-nat-state=!dstnat in-interface-list=WAN
/ip firewall nat
add action=masquerade chain=srcnat out-interface-list=WAN
/ip service
set ftp disabled=yes
set telnet disabled=yes
set www disabled=yes
set api disabled=yes
set api-ssl disabled=yes
/interface bridge port
add bridge=bridge-lan interface=ether2
add bridge=bridge-lan interface=ether3
add bridge=bridge-lan interface=ether4
