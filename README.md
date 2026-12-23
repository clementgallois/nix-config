# nix-config
Personal Nix config


Starting a config from scratch

<details>
<summary><strong>Config Desktop crypt</strong></summary>

## Chiffrement double couche Desktop NixOS (WoL + Gaming distant)

**Objectif :** permettre le Wake-on-LAN sans saisie de passphrase au boot (pour streamer via Moonshine depuis le Steam Deck / laptop), tout en protégeant `/nix/store`, les secrets `sops-nix` et les données personnelles contre le vol physique, le boot sur clé USB et les attaques *evil maid*.

### Architecture cible

* **Couche 1 — Disque complet (`LUKS2` + `TPM2` + `Lanzaboote` Secure Boot) :** déverrouillage automatique au boot uniquement si la chaîne de démarrage signée est intacte. Protège `/`, `/nix/store` et la clé privée hôte `sops-nix`.
* **Renforcement optionnel Couche 1 (`Clevis` + `Tang` sur NAS Proxmox) :** conditionne le déverrouillage automatique à **deux critères simultanés** (seuil `2/2` via `sss`) : TPM2 intact **ET** présence sur le réseau local.
* **Couche 2 — Utilisateur principal (`fscrypt` sur `ext4`) :** `/home/<user>` chiffré au repos et déverrouillé uniquement au login PAM (ReGreet). Reste illisible tant que le mot de passe utilisateur n'est pas saisi, même si la machine est allumée sur place.
* **Compte `gaming` dédié (non chiffré) :** `linger = true`, fait tourner Moonshine en arrière-plan dès le boot sans autologin sur `tty1`, avec bibliothèque Steam partagée hors de `/home` (ex. `/mnt/games`).

---

### Prérequis à vérifier avant de commencer

- [ ] Vérifier que le TPM est un **fTPM intégré au CPU** (AMD fTPM / Intel PTT) et non une puce discrète (dTPM), et que le mode UEFI est actif (`bootctl status`).
- [ ] Vérifier la partition EFI `/boot` : **≥ 512 Mo** (idéalement **1 Go**) pour accueillir les noyaux signés par Lanzaboote.
- [ ] Vérifier le système de fichiers de `/` (ou `/home`) : **`ext4`** obligatoire pour `fscrypt` (non supporté sur Btrfs/XFS).
- [ ] Sauvegarder `/home`, les clés hôtes `sops` et les jeux sur le NAS Proxmox si une réinstallation est nécessaire pour passer `/` sous LUKS2.

---

### TODO — Phase 1 : Couche 1 (`LUKS2` + `Lanzaboote` + `TPM2`)

- [ ] Installer ou migrer `/` dans un conteneur **LUKS2** (conserver une passphrase forte de secours sur le slot 0) formaté en `ext4` avec l'option `-O encrypt`.
- [ ] Activer l'initrd `systemd` avec support TPM2 et chiffrer le swap de façon éphémère (`randomEncryption.enable = true`).
- [ ] Ajouter le flake **`lanzaboote`** à la config NixOS, désactiver `systemd-boot` (`lib.mkForce false`) et activer `boot.lanzaboote`.
- [ ] Générer les clés Secure Boot (`sudo sbctl create-keys`), passer l'UEFI en *Setup Mode*, enrôler les clés (`sudo sbctl enroll-keys --microsoft` si nécessaire pour les Option ROMs GPU/matériel), puis réactiver Secure Boot dans l'UEFI.
- [ ] Vérifier après reboot que `bootctl status` affiche `Secure Boot: enabled (user)` et `TPM2 Support: yes`.
- [ ] Enrôler le TPM2 dans LUKS (PCR `7` pour éviter de casser aux mises à jour BIOS) — *sauter cette étape si tu passes directement au combo `TPM2 + Tang` ci-dessous* :
  ```bash
  # Enroll TPM2 into LUKS2 bound to Secure Boot state (PCR 7)
  sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 /dev/nvme0n1p2
  ```
- [ ] *(Optionnel — durcissement stage 2)* Vérifier le support `pcrlock` / mesure PCR 15 (`tpm2-measure-pcr=yes`) dans Lanzaboote pour verrouiller la transition initrd → stage 2.
- [ ] Tester un redémarrage complet + Wake-on-LAN : le PC doit arriver jusqu'à ReGreet sans prompt LUKS.

---

### TODO — Phase 1 (Optionnel) : Renforcement `Clevis` + `Tang` sur le NAS (`TPM2 ET LAN`)

Si le NAS est éteint ou si la tour quitte le réseau local, le TPM2 seul ne suffit plus et LUKS retombe sur le prompt de passphrase manuel.

- [ ] Déployer un LXC **Tang** sur Proxmox, restreint via le pare-feu Proxmox à l'IP / VLAN du desktop uniquement (jamais exposé sur Internet ou Wi-Fi invité).
- [ ] Idéalement, stocker le LXC Tang sur un volume Proxmox lui-même chiffré sans déverrouillage auto (protège contre le vol simultané du desktop et du NAS).
- [ ] Activer le réseau dans l'initrd et `boot.initrd.clevisLuksAskpass.enable = true` côté NixOS (métadonnées dans l'en-tête LUKS, aucun fichier `.jwe` dans `/nix/store`).
- [ ] Lier LUKS avec Clevis `sss` (seuil `2/2` : TPM2 PCR 7 **ET** serveur Tang) :
  ```bash
  # Bind LUKS2 to require BOTH an intact TPM2 state (PCR 7) AND the LAN Tang server (2-of-2 threshold)
  sudo clevis luks bind -d /dev/nvme0n1p2 sss \
    '{"t":2,"pins":{"tpm2":{"pcr_ids":"7"},"tang":{"url":"http://<tang-lxc-ip>:<port>"}}}'
  ```
- [ ] En cas de vol de la tour : faire une rotation des clés sur le serveur Tang et supprimer l'ancienne paire pour invalider définitivement le déverrouillage réseau.

---

### TODO — Phase 2 : Couche 2 (`fscrypt` sur `/home/<user>`)

- [ ] Si le flag `encrypt` n'a pas été mis au formatage `ext4`, l'activer sur la partition :
  ```bash
  # Enable native ext4 encryption feature (irreversible metadata flag, data preserved)
  sudo tune2fs -O encrypt /dev/mapper/cryptroot
  ```
- [ ] Ajouter la config NixOS (PAM `fscrypt`, Home Manager différé au login, clés SSH hors `/home`, pas de `linger` sur le compte principal).
- [ ] Fermer toute session graphique du compte principal, passer sur un TTY en **`root`** et chiffrer le dossier personnel :
  ```bash
  # Initialize fscrypt metadata once per filesystem
  fscrypt setup --all-users

  # Create an encrypted home directory bound to the PAM login password
  mv /home/main-user /home/main-user.bak
  mkdir /home/main-user
  chown main-user:users /home/main-user
  fscrypt encrypt --source=pam_passphrase --user=main-user /home/main-user

  # Copy existing data into the encrypted directory
  cp -a /home/main-user.bak/. /home/main-user/
  ```
- [ ] Redémarrer, se connecter dans ReGreet et vérifier `fscrypt status /home/main-user` (`Unlocked: Yes`), puis supprimer `/home/main-user.bak`.
- [ ] Tester après un reboot **sans login** (depuis `root` ou `gaming`) que `ls /home/main-user` n'affiche que des noms chiffrés illisibles.

---

### TODO — Phase 3 : Durcissement & garde-fous

- [ ] Vérifier l'algorithme de `hashedPasswordFile` (`sops-nix`) dans `/etc/shadow` : si `$6$` (SHA-512), régénérer le hash en **`yescrypt`** (`mkpasswd -m yescrypt`, préfixe `$y$`).
- [ ] Sauvegarder `/.fscrypt` (métadonnées/clés enveloppées uniquement) sur le NAS Proxmox.
- [ ] Protéger `/.fscrypt` contre les suppressions accidentelles (`sudo chattr +i -R /.fscrypt` — penser à `chattr -i` avant tout changement de mot de passe ou ajout de clé de secours).
- [ ] Vérifier l'absence totale d'autologin sur ReGreet et que les secrets `/run/secrets/*` restent en `root:root` (`0400`/`0600`), inaccessibles au compte `gaming`.
- [ ] *(Optionnel)* Activer `services.logind.killUserProcesses = true` si `systemd --user` empêche l'éviction propre de la clé `fscrypt` au logout.

---

### Memo NixOS (key extract)

```nix
{ lib, pkgs, ... }:
{
  # Layer 1: Lanzaboote Secure Boot + systemd-initrd TPM2 + ephemeral encrypted swap
  boot = {
    loader.systemd-boot.enable = lib.mkForce false;
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
    initrd = {
      systemd = {
        enable = true;
        tpm2.enable = true;
      };
      # Optional: enable Ethernet + Clevis in initrd to require LAN Tang server alongside TPM2
      # network.enable = true;
      # clevisLuksAskpass.enable = true;
    };
  };

  swapDevices = [
    {
      device = "/dev/disk/by-partlabel/swap";
      randomEncryption.enable = true;
    }
  ];

  # Layer 2: fscrypt PAM unlock + deferred Home Manager activation
  environment.systemPackages = with pkgs; [
    fscrypt
    sbctl
    # clevis # Uncomment if using TPM2 + Tang binding
  ];
  security.pam.enableFscrypt = true;
  home-manager.useUserService = true;

  # Main user: never linger, declare SSH keys outside /home
  users.users.main-user = {
    linger = false;
    openssh.authorizedKeys.keys = [
      # "ssh-ed25519 AAAA..."
    ];
  };
}
```

</details>
