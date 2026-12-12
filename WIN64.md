# Windows x64 dependencies

Run `.\prepare-win64.ps1` in PowerShell from this repository. Requires HTTPS access to GitHub and NuGet on first use. The script checks each download against its pinned SHA-256, caches the NuGet package and extracts only the D3DX9 release binaries and headers. The generated `win64/` directory is ignored by Git. Existing x86 libraries stay in their original locations.

| Provider | Link | Runtime |
| --- | --- | --- |
| [Valve Source SDK 2013](https://github.com/ValveSoftware/source-sdk-2013/tree/80092f45d567dd680e798f1f9245e719f5fe2155) | `win64/lib/steam_api64.lib` | `win64/bin/steam_api64.dll` |
| [Microsoft.DXSDK.D3DX 9.29.952.8](https://www.nuget.org/packages/Microsoft.DXSDK.D3DX/9.29.952.8) | `win64/lib/d3dx9.lib` | `win64/bin/D3DX9_43.dll` |

Use `win64/include` for D3DX headers and the Windows SDK for Direct3D 9. Keep Steamworks headers consistent with the calling project. Check the requested interface versions and exercise real Steam sessions separately before deploying. Review the license files under `win64/licenses` before redistribution.

The root Git attributes file and these setup instructions are plain text. For a checkout limited to x64 dependencies, set `GIT_LFS_SKIP_SMUDGE=1` during clone to avoid downloading the historical libraries.
