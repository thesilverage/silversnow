let
    keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJPjkCWyTP2OFYpj6D5L2ITvLzlfHU8Tr4/7VSLTAldu root@roost"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAOqVHnuLgQO0gdEo/NMnKXTRyjScwdhvy6kN/39WrJG cole@gaboriault.com"
    ];
in
{
    "monster.age".publicKeys = keys;
    "roost-wg.age".publicKeys = keys;
    "pihole-admin.env.age".publicKeys = keys;
    "freelay-tls-key.age".publicKeys = keys;
}
