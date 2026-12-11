# Procedure template.
# A procedure must have ACTUALLY RUN twice before it lands here.
# Two hard requirements: idempotent, and verified by a real execution (not a dry run).

## <Verb phrase: what this accomplishes>

**Preconditions:** <clean tree / credentials available / service running>
**Inputs:** <paths or parameters>
**Run:**
```bash
<exact command>
```
**Expect:** <the literal output that means success — a line, an exit code, a count>
**Idempotent:** <yes — second run produces byte-identical output | no, and why>
**Last real run:** YYYY-MM-DD, <N> items processed
**Rollback:** ```bash
<command that undoes it>
```
**Fails when:** <the conditions under which this is the wrong tool>
