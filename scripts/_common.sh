#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

degoog_setup_bun() {
    ynh_setup_source --source_id=bun --dest_dir="$install_dir/bin"
}

degoog_add_env() {
    # Normalize the boolean setting to what degoog expects
    if [[ "${public_instance:-no}" =~ ^(yes|true|1)$ ]]; then
        public_instance=true
    else
        public_instance=false
    fi

    ynh_config_add --template="env" --destination="$install_dir/.env"
    chmod 600 "$install_dir/.env"
    chown "$app:$app" "$install_dir/.env"
}
