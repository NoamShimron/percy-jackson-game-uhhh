# Windows download advisory

**The original single-file Windows build remains withdrawn.** A player reported that Chrome blocked the game download and Microsoft Defender identified `Trojan:Script/Ulthar.A!ml`. The cause is unresolved. A matching hash identifies a file but cannot establish that it is safe.

Keep the previous archive and executable quarantined or removed. Do not restore, run, redistribute or add exclusions for them. Older Git commits, cached copies and earlier repository archives may still contain that download. Leave browser and antivirus protections on. If any new download triggers an alert, stop and record the detection and affected filename in Windows Security → Protection history. Avoid sharing personal paths or private data.

## Identifying the withdrawn files

The reported distribution came from commit `6dea8926352509fcdcecef021d461c5d5fc576db`. The SHA-256 values below identify the files in that commit. There is no need to retrieve them to compare hashes.

| File | SHA-256 |
| --- | --- |
| ICHOR-Windows.zip | `a77ecb255bf03aaa20a734dad893b3d86953b8f1d129822ee88b37120fe97c50` |
| ICHOR.exe | `695d0e594242335212f5b57320a21595e87780bf4821d34a878bfab68844c5ad` |

## Windows portable edition

The current ZIP contains a folder named `ICHOR`. Its unsigned executable matches the unmodified Windows x64 release runtime from [Godot 4.7.2](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable) byte for byte. The separate data pack contains the game. Keep both files together. This edition includes no launcher, native extensions or installer.

| File | SHA-256 |
| --- | --- |
| ICHOR-Portable-Windows-x64.zip | `01b55e1a5184bebcdbd6e36c5c31ef835e354d867c85ea9452917b4d97875aa1` |
| ICHOR/ICHOR.exe | `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562` |
| ICHOR/ICHOR.pck | `d1807717ec5f06cf6999b38690081a2694524c38a013099de1389431eb1d52a9` |

[Windows validation](https://github.com/NoamShimron/percy-jackson-game-uhhh/actions/runs/50111283823) checked all three hashes. Microsoft Defender completed a custom scan of the ZIP and extracted files with archive scanning enabled and no detections reported. The runner used signature version 1.465.81.0, four days old. A live signature update had been unavailable. The executable then passed a headless launch test on Windows Server 2025. ClamAV also reported no detections. Graphical startup and gameplay were checked under Wine without an audio device.

Scan results apply to the specified files, signatures and test environment. They cannot guarantee that Chrome, SmartScreen or another Defender configuration will accept the download. If you receive an alert, stop and keep the file quarantined. The earlier detection is unresolved. [Microsoft security review](https://www.microsoft.com/en-us/wdsi/filesubmission) is available to investigate a detection.

The separate source ZIP includes the readable project and tests. Only open projects you trust.
