--[[
================================================================================
COMMAND PE 2.4.5 - LUA TUTORIAL
Communication Networks (Point To Point Communication System)
================================================================================

IMPORTANT: Command PE 2.4.5 or later only. These functions do not exist in CMO.

OVERVIEW:
With the Point To Point Communication System (PPCS) a contact is no longer
shared with the whole side. Units only share contacts with the units they are
networked with, and only if their comm devices are compatible and in range.
A network is called a "cluster" in the Comm Data Manager.

This tutorial shows the basic Lua functions:

1. Turning PPCS on
2. Creating a network
3. Adding units to a network (three ways)
4. Reading which networks a unit is in
5. Removing units from a network (three ways)
6. Clearing and deleting networks

SCENARIO:
Four BLUE destroyers, 10 nm apart. ALFA, BRAVO and CHARLIE form a network
called 'TF-NET'. DELTA is left out of it.

HOW TO RUN:
Open the Lua Script Console in a blank scenario and run this file. It builds
its own scenario (Tool_BuildBlankScenario wipes whatever is loaded).
The results are printed to the console.
================================================================================
]]

-- ============================================================================
-- SECTION 1: SCENARIO SETUP
-- ============================================================================

Tool_BuildBlankScenario('DB3K_519.db3')
ScenEdit_AddSide({side = 'BLUE'})
ScenEdit_SetStartTime({DateFormat = 'DDMMYYYY', Date = '22.2.2026', Time = '07.00.00', Duration = '0:4:0'})
ScenEdit_SetTime({DateFormat = 'DDMMYYYY', Date = '22.2.2026', Time = '07.00.00'})

-- Four DDG 79 Oscar Austin (DBID 803). They carry HF/VHF/UHF radios, Link 11
-- and Link 16, so they can talk to each other at this range.
local SHIPS = {}
local NAMES = {'ALFA', 'BRAVO', 'CHARLIE', 'DELTA'}
for i, name in ipairs(NAMES) do
    SHIPS[name] = ScenEdit_AddUnit({side = 'BLUE', type = 'Ship', name = name, dbid = 803,
        latitude = 30.0 + (i - 1) * (10 / 60), longitude = -70.0, heading = 0, speed = 0})
end

-- Helper: print the networks a unit belongs to.
-- unit:getNets() returns a table of Network wrappers, or nil if the unit has
-- never been in a network. "or {}" covers both cases.
local function PrintNets(unit)
    local names = {}
    for _, net in ipairs(unit:getNets() or {}) do
        names[#names + 1] = net.name
    end
    print(string.format('  %-8s -> %s', unit.name, #names > 0 and table.concat(names, ', ') or '(no network)'))
end

local function PrintAll(title)
    print(title)
    for _, name in ipairs(NAMES) do PrintNets(SHIPS[name]) end
end

-- ============================================================================
-- SECTION 2: TURN ON THE POINT TO POINT COMMUNICATION SYSTEM
-- ============================================================================
-- Networks only have an effect when this realism setting is on. With it off
-- the functions below still work, but contacts are shared side-wide as usual.
--
-- Order matters: once PPCS is on, every NEW unit is automatically placed in a
-- generic network ("Generic # n"). We turn it on AFTER adding the ships, so
-- the only networks are the ones this script creates.

ScenEdit_UpdateRSetting('PointToPointComm', true)

-- ============================================================================
-- SECTION 3: CREATE A NETWORK
-- ============================================================================
-- Networks belong to a side. createNetwork returns a Network wrapper with two
-- read-only fields: name and id.

local side = VP_GetSide({side = 'BLUE'})
local net = side:createNetwork('TF-NET')
print('Created network: name=' .. net.name .. '  id=' .. net.id)

-- Names are unique per side: a second network with the same name is refused.
local dup = side:createNetwork('TF-NET')
print('Creating TF-NET again returns: ' .. tostring(dup))   -- nil

-- ============================================================================
-- SECTION 4: ADD UNITS TO THE NETWORK
-- ============================================================================
-- Three equivalent ways. All of them return true on success, false if the
-- network or the unit is not found.

-- 4.1 From the side, by network name and unit GUID
side:addUnitToNetwork('TF-NET', SHIPS.ALFA.guid)

-- 4.2 From the network wrapper, by unit GUID
net:addUnit(SHIPS.BRAVO.guid)

-- 4.3 From the unit, by network name (the network id also works)
SHIPS.CHARLIE:addToNet('TF-NET')

PrintAll('After adding ALFA, BRAVO and CHARLIE:')

-- A unit can be in several networks at once. Here BRAVO also joins a second
-- network with DELTA, so BRAVO is the only bridge between DELTA and the rest.
local relay = side:createNetwork('RELAY-NET')
relay:addUnit(SHIPS.BRAVO.guid)
relay:addUnit(SHIPS.DELTA.guid)

PrintAll('After creating RELAY-NET (BRAVO + DELTA):')

-- ============================================================================
-- SECTION 5: LIST THE SIDE'S NETWORKS
-- ============================================================================
-- side:networks() is a method (call it with ':'), not a field.

print('Networks on side BLUE:')
for _, n in ipairs(side:networks()) do
    print('  ' .. n.name .. '  (id ' .. n.id .. ')')
end

-- ============================================================================
-- SECTION 6: REMOVE UNITS FROM A NETWORK
-- ============================================================================
-- The three removal calls mirror the three add calls.

-- 6.1 From the side
side:removeUnitFromNetwork('TF-NET', SHIPS.ALFA.guid)

-- 6.2 From the network wrapper
relay:removeUnit(SHIPS.DELTA.guid)

-- 6.3 From the unit
SHIPS.CHARLIE:removeFromNet('TF-NET')

PrintAll('After removing ALFA and CHARLIE from TF-NET, and DELTA from RELAY-NET:')

-- ============================================================================
-- SECTION 7: CLEAR AND DELETE NETWORKS
-- ============================================================================

-- clear() removes every unit but keeps the network.
net:clear()
PrintAll('After TF-NET:clear():')

-- remove() deletes the network. side:removeNetwork(name) does the same by name.
net:remove()
side:removeNetwork('RELAY-NET')

local left = side:networks()
print('Networks left on side BLUE: ' .. #left)

-- After remove(), the 'net' variable still exists but points to nothing:
-- its methods return true and do nothing. Don't reuse it.
net = nil
relay = nil

print('Tutorial complete.')
