# Description of files

### rk3568_bl31_v1.44.elf
* Source: [gitlab.com/firefly-linux/rkbin/...](https://gitlab.com/firefly-linux/rkbin/-/archive/rk356x/linux5.10_release_v1.4.0a/rkbin-rk356x-linux5.10_release_v1.4.0a.tar.gz)
* Path to file in the archive: "rkbin-rk356x-linux5.10_release_v1.4.0a/bin/rk35/rk3568_bl31_v1.44.elf"


### rk3568_ddr_1560MHz_v1.19.bin
* Source: [gitlab.com/firefly-linux/rkbin/...](https://gitlab.com/firefly-linux/rkbin/-/archive/rk356x/linux5.10_release_v1.4.0a/rkbin-rk356x-linux5.10_release_v1.4.0a.tar.gz)
* Path to file in the archive: "rkbin-rk356x-linux5.10_release_v1.4.0a/bin/rk35/rk3568_ddr_1560MHz_v1.19.bin"
* File was modified with the following commands:
```bash
# command inside the folder "robin-rk356x-linux 5.10_release _v1.4.0a"

# read configuration
./tools/ddrbin_tool rk3568 -g tpl_custom_config.txt bin/rk35/rk3568_ddr_1560MHz_v1.19.bin
# change baudrate
sed -i 's/uart baudrate=1500000/uart baudrate=115200/g' tpl_custom_config.txt
# write configuration
./tools/ddrbin_tool rk3568 tpl_custom_config.txt bin/rk35/rk3568_ddr_1560MHz_v1.19.bin
```
