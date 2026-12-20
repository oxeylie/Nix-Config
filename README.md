# My personnal nix configuration

## Secrets editig

To edit [secrets](./flake/secrets/): 

```bash
SOPS_AGE_KEY_FILE=/path/to/keys.txt sops --config /path/to/.sops.yaml secrets.yaml
```
