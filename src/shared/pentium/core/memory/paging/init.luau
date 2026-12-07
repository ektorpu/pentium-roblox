--!strict
--!native
const module = {}

const page_types = require("@self/page_types")
const mem_types = require("./mem_types")

--// TODO mark 4 MiB pages inop in cpuid

local paged: boolean
local phys_accessors: mem_types.PhysAccessor
local cr3_base: number

const pd_cache: {page_types.TableEntry} = {}
const pt_cache: {{page_types.TableEntry}} = {}

const ACCESSED_MASK = bit32.lshift(1, 5)
const ENTRY_BASE_MASK = 0xFFFFF000

const function read_entry(table_base: number, index: number): page_types.TableEntry
    const pte_base = table_base + index * 4
    const pte = phys_accessors.read_u32(pte_base)
    
    phys_accessors.write_u32(pte, bit32.bor(pte, ACCESSED_MASK)) --// Set accessed bit
    
    return {
        base = bit32.band(pte, ENTRY_BASE_MASK),
        cache_disable = bit32.extract(pte, 4) == 1,
        present = bit32.band(pte, 0b1) == 1,
        user = bit32.extract(pte, 2) == 1,
        writable = bit32.extract(pte, 1) == 1,
        write_thru = bit32.extract(pte, 3) == 1,
    }
end

const function patch_pte(pde: page_types.TableEntry, pte: page_types.TableEntry): ()
    pte.present = pte.present and pde.present
    pte.writable = pte.writable and pde.writable
    pte.user = pte.user and pde.user
end

const function get_pte(dir: number, tab: number): page_types.TableEntry
    local local_pt_cache = pt_cache[dir]
    
    if (local_pt_cache) then
        const pte = local_pt_cache[tab]
        if (pte) then return pte end
    else
        local_pt_cache = {}
        pt_cache[dir] = local_pt_cache 
    end

    local pde = pd_cache[dir]
    if (not pde) then
        pde = read_entry(cr3_base, dir)
        pd_cache[dir] = pde
    end

    const pte = read_entry(pde.base, tab)
    patch_pte(pde, pte)
    local_pt_cache[tab] = pte

    return pte
end

const function translate_paged(address: number): number
    if (not paged) then return address end
    --// TODO protected check maybe

    const dir = bit32.rshift(address, 22)
    const tab = bit32.extract(address, 12, 10)
    const offset = bit32.band(address, 0xFFF)
    const pte = get_pte(dir, tab)

    return pte.base + offset
end

function module.update_cr3(new: number): ()
    cr3_base = bit32.band(new, ENTRY_BASE_MASK)
end

function module.reset(accessors: mem_types.PhysAccessor): ()
    paged = false
    phys_accessors = accessors
    cr3_base = 0
    
    table.clear(pd_cache)
    table.clear(pt_cache)
end

return module