{
  hostname,
  inputs,
  ...
}:
{
  # sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  sops.age.keyFile = "/var/lib/private/a-k/xw.p";
  sops.defaultSopsFile = "${inputs.self}/creds/sops/${hostname}/default.yaml";
}
