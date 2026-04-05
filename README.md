# uf2-maker

UF2 Maker is my second Lua program, it can turn a binary into a [UF2 binary](https://github.com/microsoft/uf2). Currently you cannot change the family ID from the CLI arguments, but it's just one line (line 10). For example, if your device's family ID is 0x12345678 change it to `FAMILY_ID = {0x12, 0x34, 0x56, 0x78}`.

I'm mainly making this for my [Cortex-M0+](https://en.wikipedia.org/wiki/ARM_Cortex-M#Cortex-M0+) Raspberry Pico, which follows the [ARMv6-M Architecture](https://developer.arm.com/documentation/ddi0419/latest)

I built this program to use it with my assembler, [PotatoASM](https://github.com/pranavcl/potato-asm).

