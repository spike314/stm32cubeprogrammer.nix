```bash
nix build
ls result/bin/STM32CubeProgrammerLauncher
```

Once you have default.nix you add to the system configuration:
```
imports = [
  ~/code/stm32cubeprogrammer_nix
]
