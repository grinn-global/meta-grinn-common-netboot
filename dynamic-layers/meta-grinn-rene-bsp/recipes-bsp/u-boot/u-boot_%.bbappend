inherit grinn-netboot

do_configure:append:grinn-rene-v2h-som() {
    grinn_validate_netboot_env

    cat > ${WORKDIR}/grinn-netboot.env <<EOF
bootcmd=if test "\${netboot}" = 1; then run netboot_run; else run mmc_boot; fi
netboot=1
netboot_server_ip=${NETBOOT_SERVER_IP}
netboot_server_subdir=${NETBOOT_SERVER_SUBDIR}
netboot_set_bootargs=
    setenv bootargs console=ttySC0,115200 earlycon root=/dev/nfs rw
    nfsroot=\${netboot_server_ip}:/\${netboot_server_subdir},vers=4,proto=tcp
    ip=dhcp rootwait
netboot_setup_net=
    setenv autoload no; dhcp && setenv serverip \${netboot_server_ip}
netboot_load_kernel=tftpboot \${kernel_addr_r} \${netboot_server_subdir}/Image
netboot_load_fdt=tftpboot \${fdt_addr_r} \${netboot_server_subdir}/\${fdtfile}
netboot_apply_dtbo=
    fdt addr \${fdt_addr_r} && fdt resize \${fdt_resize} &&
    for overlay in \${dtbo}; do
        tftpboot \${fdtoverlay_addr_r}
            \${netboot_server_subdir}/\${overlay}.dtbo &&
        fdt apply \${fdtoverlay_addr_r} || exit 1;
    done
netboot_load_firmware=
    if env exists load_opencva; then
        tftpboot \${ocaaddr} \${netboot_server_subdir}/\${ocabin} &&
        tftpboot \${codaddr} \${netboot_server_subdir}/\${codbin};
    else true; fi
netboot_run=
    run netboot_setup_net && run netboot_set_bootargs &&
    run netboot_load_firmware && run netboot_load_kernel &&
    run netboot_load_fdt && run netboot_apply_dtbo && run bootimage
EOF

    install -D -m 0644 ${WORKDIR}/grinn-netboot.env \
        ${S}/board/renesas/rzv2h-dev/rzv2h-dev.env
}
