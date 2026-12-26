# Fork notes

This fork follows [visualboyadvance-m/visualboyadvance-m](https://github.com/visualboyadvance-m/visualboyadvance-m)
and builds it **without the DLSS NR display filter**. Everything else is upstream.

## Branches

| Branch    | What it is                                                        |
|-----------|-------------------------------------------------------------------|
| `master`  | Mirror of upstream `master`. Fast-forward only, no own commits.   |
| `no-dlss` | Default branch: `master` plus the changes listed below.           |

## What is different from upstream

1. **`ENABLE_DLSS_NR` CMake option** (`cmake/Options.cmake`, and the
   `add_subdirectory(third_party/dlss-nr-on-vulkan)` condition in the top
   `CMakeLists.txt`). Upstream builds the filter whenever `ENABLE_VULKAN` is on;
   this option separates the two. It defaults to `ON`, so a plain build is the
   same as upstream's. With `-DENABLE_DLSS_NR=OFF` the Vulkan renderer stays and
   the filter, its model weights and its shaders are left out of the binary.
   No frontend code is changed: upstream already guards it with
   `VBAM_ENABLE_DLSS_NR` and `dlssnr::Available()`, and hides the DLSS-NR tab.
2. **`.github/workflows/windows-x64-no-dlss.yml`**: builds the 64-bit Windows
   wxWidgets port on every push to `no-dlss` with `-DENABLE_DLSS_NR=OFF
   -DENABLE_ONLINEUPDATES=OFF` (the updater would offer upstream's builds) and
   uploads `visualboyadvance-m.exe` as the artifact
   `visualboyadvance-m-Win-x86_64-no-dlss`.
3. **`sync-upstream.cmd`** and this file.

The DLSS NR source tree is still in the repository, untouched. Deleting it would
make every merge from upstream conflict; leaving it out of the build does not.

## Updating from upstream

Run `sync-upstream.cmd`. It fast-forwards `master`, merges it into `no-dlss`
and pushes both; the workflow then builds the new binary.

The only files that can conflict are `cmake/Options.cmake` (the block right
after the `ENABLE_VULKAN` / `ENABLE_MOLTENVK` section) and the one-line
condition in `CMakeLists.txt`. If upstream ever adds its own switch for the
filter, drop ours and pass theirs in the workflow.

## Local clone

The model weights are 1.5 GB. To leave them out of a checkout:

```
git clone --filter=blob:none --no-checkout https://github.com/LuismaSP89/visualboyadvance-m.git
cd visualboyadvance-m
git sparse-checkout set --no-cone "/*" "!/third_party/dlss-nr-on-vulkan/weights/"
git checkout no-dlss
```
