# Windows download advisory

**The standalone Windows build is withdrawn.** A player reported that Chrome blocked the game download and Microsoft Defender identified `Trojan:Script/Ulthar.A!ml`. The cause is unresolved. A matching hash identifies a file but cannot establish that it is safe.

Keep the previous archive and executable quarantined or removed. Do not restore, run, redistribute or add exclusions for them. Older Git commits, cached copies and earlier repository archives may still contain that download. Leave browser and antivirus protections on. If any new download triggers an alert, stop and record the detection and affected filename in Windows Security → Protection history. Avoid sharing personal paths or private data.

## Identifying the withdrawn files

The reported distribution came from commit `6dea8926352509fcdcecef021d461c5d5fc576db`. The SHA-256 values below identify the files in that commit. There is no need to retrieve them to compare hashes.

| File | SHA-256 |
| --- | --- |
| ICHOR-Windows.zip | `a77ecb255bf03aaa20a734dad893b3d86953b8f1d129822ee88b37120fe97c50` |
| ICHOR.exe | `695d0e594242335212f5b57320a21595e87780bf4821d34a878bfab68844c5ad` |

## Distribution policy

The current game download contains the readable Godot project, assets and documentation. Projects run code when opened or played. Review the source and use a trusted official editor. No Windows executable, compiled game pack, native extension or installer is included.

Keep native releases on hold pending investigation and [Microsoft security review](https://www.microsoft.com/en-us/wdsi/filesubmission). Verify the provenance of the build tools, review the exported contents and test any future candidate on Windows with up-to-date protections before distribution.
