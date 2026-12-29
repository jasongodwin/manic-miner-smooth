# Manic Miner, smooth version

An unofficial patch for the ZX Spectrum game Manic Miner (Software Projects release). It draws faster, without tearing, and shows twice as many pictures. The rules and pace of the game are unchanged.

**The game is not included.** You need your own copy of the tape: the Software Projects `.tzx`, 33,299 bytes.

## Use it

    python3 apply.py "your original.tzx" smooth.tzx

The script checks that your tape is the right one and never changes it. `manic-miner-smooth.ips` also works in any IPS patching tool.

## Files

- `manic-miner-smooth.ips`: only the bytes that differ
- `apply.py`: applies the patch and checks the result
- `Manic_Miner_changes.asm`: the source of the changes (sjasmplus)

## Credit

Manic Miner was written by Matthew Smith and belongs to its rights holders. This project is not connected to them or approved by them.
