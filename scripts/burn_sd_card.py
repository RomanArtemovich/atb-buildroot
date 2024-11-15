#!/bin/python3

import sys, os, json

try:
	print("----------------------------------------")
	print("Image list:\n")

	for i in range(1, len(sys.argv)):
		print(f"{i}: {sys.argv[i]}")

	sel = input('\nSelect image (number): ')

	if not sel.isnumeric():
		print("\nerror: input is not a number!")
		exit(1)

	if not 1 <= int(sel) < len(sys.argv):
		print("\nerror: input number out of range!")
		exit(1)

	TARGET = sys.argv[int(sel)]

	print("----------------------------------------")
	print("Storage list:\n")

	lsblk = json.loads(os.popen("lsblk -O --nodeps -e7 -A --json").read())

	devices=[]

	devices.append(None) # 0 item

	for i in range(0, len(lsblk['blockdevices'])):
		path = lsblk['blockdevices'][i]['path']
		tran = lsblk['blockdevices'][i]['tran']
		size = lsblk['blockdevices'][i]['size']
		model = lsblk['blockdevices'][i]['model']

		if lsblk['blockdevices'][i]['hotplug']:
			devices.append([path, tran, size, model])



	for i in range(1, len(devices)):
		print('{:>3}: {:<10} {:<10} {:<10} {:<10}'.format(i, *devices[i]))

	sel = input('\nSelect storage (number): ')

	if not sel.isnumeric():
		print("\nerror: input is not a number!")
		exit(1)

	if not 1 <= int(sel) < len(sys.argv):
		print("\nerror: input number out of range!")
		exit(1)

	STORAGE = devices[int(sel)][0]

	print("----------------------------------------")
	print(f"Image:   {TARGET}")
	print(f"Storage: {STORAGE}")

	sel = input('\nDo you want to continue? [y/N] ')

	# check
	if sel.upper() != "Y":
		exit(1)

	print("----------------------------------------")
	print("Burning...\n")

	image = f"output/{TARGET}/images/sd_emmc_{TARGET}.img"
	dd_flags = "bs=1M status=progress oflag=direct"

	os.system(f"dd if={image} of={STORAGE} {dd_flags}; sync")

	print("----------------------------------------")
	print("COMPLETE")

except:
	print("\nAbort.")
