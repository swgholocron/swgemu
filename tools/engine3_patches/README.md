# Local engine3 changes

These exist only here: the engine3 submodule points at upstream, which we cannot push to.
On a fresh clone, inside MMOCoreORB/utils/engine3 (base 4cbf393):

    git am ../../../tools/engine3_patches/0*.patch
    git apply ../../../tools/engine3_patches/uncommitted-netstatus-timeout.diff
