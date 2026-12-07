--!strict

--// TODO check page caching behavior
export type TableEntry = {
    present: boolean,
    writable: boolean,
    user: boolean,
    
    read base: number,
    read write_thru: boolean,
    read cache_disable: boolean,
}

return nil