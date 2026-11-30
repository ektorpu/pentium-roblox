--!strict
--!native
const types = require("./reg_types")

const UINT8_WIDTH = 8
const UINT16_WIDTH = 16
const UINT32_WIDTH = 32

local bit_index = 0
const function resb(width: number): number
    bit_index += width
    return bit_index - width
end

const eax = resb(UINT32_WIDTH)
const ebx = resb(UINT32_WIDTH)
const ecx = resb(UINT32_WIDTH)
const edx = resb(UINT32_WIDTH)

const registers: {[types.Register]: types.RegisterConfig} = {
    EAX = {
        width = UINT32_WIDTH,
        offset = eax
    },
    
    AX = {
        width = UINT16_WIDTH,
        offset = eax
    },

    AL = {
        width = UINT8_WIDTH,
        offset = eax
    },

    AH = {
        width = UINT8_WIDTH,
        offset = eax + UINT8_WIDTH
    },
    
    EBX = {
        width = UINT32_WIDTH,
        offset = ebx
    },
        
    BX = {
        width = UINT16_WIDTH,
        offset = ebx
    },

    BL = {
        width = UINT8_WIDTH,
        offset = ebx
    },

    BH = {
        width = UINT8_WIDTH,
        offset = ebx + UINT8_WIDTH
    },

    ECX = {
        width = UINT32_WIDTH,
        offset = ecx
    },
    
    CX = {
        width = UINT16_WIDTH,
        offset = ecx
    },

    CL = {
        width = UINT8_WIDTH,
        offset = ecx
    },

    CH = {
        width = UINT8_WIDTH,
        offset = ecx + UINT8_WIDTH
    },

    EDX = {
        width = UINT32_WIDTH,
        offset = edx
    },
        
    DX = {
        width = UINT16_WIDTH,
        offset = edx
    },

    DL = {
        width = UINT8_WIDTH,
        offset = edx
    },

    DH = {
        width = UINT8_WIDTH,
        offset = edx + UINT8_WIDTH
    },
}

return {
    registers = registers,
    regfile_size = math.ceil(bit_index / 8)
}