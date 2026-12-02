# Command PE - Communication Networks with Lua

#### CPE 2.4.5

Companion to `CommNetworks_Tutorial.lua`. The script builds four BLUE destroyers and walks through the basic Lua functions of the Point To Point Communication System (PPCS): create a network, add units to it, read which networks a unit is in, remove units and delete the network.

IMPORTANT: Command PE 2.4.5 or later only. These functions do not exist in CMO.

---

## Table of Contents

1. [What a network is](#what-a-network-is)
2. [Turning PPCS on](#turning-ppcs-on)
3. [Creating a network](#creating-a-network)
4. [Adding units](#adding-units)
5. [Reading a unit's networks](#reading-a-units-networks)
6. [Removing units](#removing-units)
7. [Clearing and deleting networks](#clearing-and-deleting-networks)
8. [Function reference](#function-reference)
9. [Things to watch for](#things-to-watch-for)

---

## What a network is

Without PPCS, every contact a unit detects is shared with its whole side. With PPCS, a unit only passes contacts to the units it shares a network with, and only if their comm devices are compatible and in range. Being in the same network gives permission to talk, not the ability: range and device compatibility still decide whether the message gets through.

A unit can be in several networks. A unit in two networks can relay contacts between them.

In the Comm Data Manager (Tools > Comm Data Manager) networks are shown as **clusters**.

## Turning PPCS on

```lua
ScenEdit_UpdateRSetting('PointToPointComm', true)
```

Networks only have an effect with this realism setting on. With it off, the network functions still run and return `true`, but contacts are shared side-wide as usual.

Once PPCS is on, **every new unit is automatically placed in a generic network** ("Generic # n"). If you want full control of who talks to whom, add your units first and turn PPCS on afterwards, as the tutorial does.

## Creating a network

Networks belong to a side:

```lua
local side = VP_GetSide({side = 'BLUE'})
local net = side:createNetwork('TF-NET')

print(net.name)   -- 'TF-NET'
print(net.id)     -- '<sideGUID>_<sideGUID>_0'
```

`createNetwork` returns `nil` if the side already has a network with that name. Two different sides can each have a network with the same name.

## Adding units

There are three ways to do the same thing. All return `true` on success and `false` if the network or the unit is not found:

```lua
side:addUnitToNetwork('TF-NET', unitA.guid)   -- from the side
net:addUnit(unitB.guid)                       -- from the network
unitC:addToNet('TF-NET')                      -- from the unit
```

A unit can only join a network of its own side: adding a unit from another side returns `false`.

## Reading a unit's networks

```lua
for _, n in ipairs(unit:getNets() or {}) do
    print(n.name)
end
```

`getNets()` returns a table of Network objects. It returns `nil` if the unit has never been in a network, so always add `or {}`.

To list every network of a side, use `side:networks()`. It is a method, so call it with `:`.

## Removing units

The three removal calls mirror the add calls:

```lua
side:removeUnitFromNetwork('TF-NET', unitA.guid)
net:removeUnit(unitB.guid)
unitC:removeFromNet('TF-NET')
```

## Clearing and deleting networks

```lua
net:clear()                    -- removes every unit, keeps the network
net:remove()                   -- deletes the network
side:removeNetwork('TF-NET')   -- deletes it by name
```

## Function reference

| Function | Returns |
|---|---|
| `side:createNetwork(netName)` | Network, or `nil` if the name exists on that side |
| `side:removeNetwork(netName)` | `true` / `false` |
| `side:addUnitToNetwork(netName, unitGUID)` | `true` / `false` |
| `side:removeUnitFromNetwork(netName, unitGUID)` | `true` / `false` |
| `side:networks()` | table of Network |
| `unit:addToNet(netName)` | `true` / `false` |
| `unit:removeFromNet(netName)` | `true` / `false` |
| `unit:getNets()` | table of Network, or `nil` |
| `net:addUnit(unitGUID)` | `true` / `false` |
| `net:removeUnit(unitGUID)` | `true` / `false` |
| `net:clear()` | `true` / `false` |
| `net:remove()` | `true` / `false` |
| `net.name`, `net.id` | read-only strings |

`addUnitToNetwork`, `addToNet` and `removeFromNet` also accept the network `id` instead of its name.

Full reference: [Command Lua Docs, Network wrapper](https://commandlua.github.io/assets/Wrappers.html#wrapper_Network).

## Things to watch for

- **There is no `ScenEdit_GetNetwork()`.** Get a network from `createNetwork`, `side:networks()` or `unit:getNets()`.
- **`net.name` is read-only.** To rename, create a new network and move the units.
- **Don't keep a network's `id` across deletions.** A new network can get the id of one you removed. Refer to networks by name.
- **A deleted network's object is not invalidated.** After `net:remove()` its methods still return `true` but do nothing. Set the variable to `nil`.
- **The network has no member list.** To find a network's units, loop over the side's units and check `getNets()`.
