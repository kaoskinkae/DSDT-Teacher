DefinitionBlock ("", "DSDT", 2, "DEMO", "LESSON", 1)
{
    // Teaching example only. Intentionally invalid ASL.
    External (GPLD, IntObj)

    Method (TEST, 1, NotSerialized)
    {
        If (Arg0)
        {
            Return (Zero)
        }
        Else
        {
            Return (GPLD) /* External reference */
            One
            0x04
        }
    }

    // Can you spot the next syntax error?
    Method (NEXT, 0, NotSerialized)
    {
        Return (One)
        0x06
    }
}
