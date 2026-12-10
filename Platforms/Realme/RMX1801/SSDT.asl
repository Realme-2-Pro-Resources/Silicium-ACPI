DefinitionBlock ("SSDT.aml", "SSDT", 2, "REALME", "RMX1801", 3)
{
    External (\_SB.GIO0, DeviceObj)

    Scope (\_SB)
    {
        Name (PSUB, "MTP00660")

        /* BLSP1 QUP4 in SPI mode. The common Starlord DSDT does not define QUP4; each device picks its function (I2C4 or SPI4) */
        Device (SPI4)
        {
            Name (_HID, "QCOM601D")
            Name (_CID, "QCOM001D")
            Name (_UID, 4)

            Name (_CRS, ResourceTemplate ()
            {
                Memory32Fixed (ReadWrite, 0x0C178000, 0x00000600)
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x82 }
            })

            Method (_SUB, 0, NotSerialized) { Return (\_SB.PSUB) }
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
        }

        /* Realme 2 Pro (18321) SPI In-Cell Touchscreen (Novatek NT36672A / Himax HX83112A) */
        Device (TSC1)
        {
            Name (_HID, "RMXT1801")
            Name (_UID, 1)
            Name (_DEP, Package () { \_SB.GIO0, \_SB.SPI4 })

            Name (_CRS, ResourceTemplate ()
            {
                SpiSerialBusV2 (
                    0x0000,
                    PolarityLow,
                    FourWireMode,
                    8,
                    ControllerInitiated,
                    9600000,
                    ClockPolarityLow,
                    ClockPhaseFirst,
                    "\\_SB.SPI4",
                    0x00,
                    ResourceConsumer,
                    ,
                    Exclusive,
                )

                /* TLMM GPIO 67 (0x43): Touch Interrupt (Falling Edge, PullUp) */
                GpioInt (Edge, ActiveLow, Exclusive, PullUp, 0x0000, "\\_SB.GIO0", 0x00, ResourceConsumer, , )
                {
                    0x0043
                }

                /* TLMM GPIO 66 (0x42): Touch Reset */
                GpioIo (Exclusive, PullDefault, 0x0000, 0x0000, IoRestrictionOutputOnly, "\\_SB.GIO0", 0x00, ResourceConsumer, , )
                {
                    0x0042
                }
            })

            Method (_SUB, 0, NotSerialized) { Return (\_SB.PSUB) }
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
        }

        /* Realme 2 Pro SDM660 Adreno 512 GPU + GPUCC + KGSL SMMU + MDP5 + GCC */
        Device (GPU0)
        {
            Name (_HID, "RMXG0512")
            Name (_CID, "QCOM0512")
            Name (_UID, 0)
            Name (_CCA, 0)

            Name (_CRS, ResourceTemplate ()
            {
                /* 0: KGSL-3D0 (Adreno 512 0x05010200 RBBM/CP/SP/TP/RB/UCHE/VBIF) */
                Memory32Fixed (ReadWrite, 0x05000000, 0x00040000)
                /* 1: GPUCC + GDSC (gpu_pll0, gfx3d_clk_src, gdsc_gpu_cx/gx) */
                Memory32Fixed (ReadWrite, 0x05065000, 0x00009000)
                /* 2: KGSL SMMUv2 */
                Memory32Fixed (ReadWrite, 0x05040000, 0x00010000)
                /* 3: MDSS MDP5 (VSync & scanout; DSI PHY left in continuous-splash) */
                Memory32Fixed (ReadWrite, 0x0C900000, 0x00090000)
                /* 4: GCC Clock Controller (gcc_gpu_cfg_ahb / bimc_gfx / gpll0) */
                Memory32Fixed (ReadWrite, 0x00100000, 0x00080000)

                /* 0: Adreno 512 KGSL-3D0 IRQ (GIC SPI 0x12C + 32 = 0x14C) */
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x14C }
                /* 1: MDSS MDP5 IRQ (GIC SPI 0x53 + 32 = 0x73) */
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, ) { 0x73 }
            })

            Method (_SUB, 0, NotSerialized) { Return (\_SB.PSUB) }
            Method (_STA, 0, NotSerialized) { Return (0x0F) }
        }
    }
}
