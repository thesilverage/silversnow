let
    adminKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAOqVHnuLgQO0gdEo/NMnKXTRyjScwdhvy6kN/39WrJG cole@gaboriault.com";
    roostKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJPjkCWyTP2OFYpj6D5L2ITvLzlfHU8Tr4/7VSLTAldu root@roost"
        adminKey
    ];
    eardstapaHostKey = null; # Set to Eardstapa's public SSH host key during provisioning.
in
{
    "hosts/roost/secrets/monster.age".publicKeys = roostKeys;
    "hosts/roost/secrets/roost-wg.age".publicKeys = roostKeys;
    "hosts/roost/secrets/pihole-admin.env.age".publicKeys = roostKeys;
    "hosts/roost/secrets/freelay-tls-key.age".publicKeys = roostKeys;
} // (if eardstapaHostKey == null then {} else {
    "hosts/eardstapa/secrets/eardstapa-wg.age".publicKeys = [ eardstapaHostKey adminKey ];
})
