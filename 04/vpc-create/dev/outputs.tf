output ec2_ip {
    value = module.ec2.public_ip
}

output ec2_url {
    value = "http://${module.ec2.public_ip}"
}

output ec2_ssh {
    value = "ssh -i ./id_ed25519 ec2-user@${module.ec2.public_ip}"
}