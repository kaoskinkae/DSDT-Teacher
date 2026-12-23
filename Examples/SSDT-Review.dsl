DefinitionBlock ("", "SSDT", 2, "DEMO", "REVIEW", 1)
{
    External (\_SB.PCI0, DeviceObj)
    Scope (\_SB.PCI0)
    {
        Method (TST0, 1, NotSerialized)
        {
            If (Arg0) { Return (One) }
        }
    }
}
