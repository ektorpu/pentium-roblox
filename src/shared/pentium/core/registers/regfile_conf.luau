--!strict
--!native
const types = require("./reg_types")

const UINT8_W = 8
const UINT16_W = 16
const UINT32_W = 32

local bit_index = 0
const function resb(width: number): number
    bit_index += width
    return bit_index - width
end

const eax = resb(UINT32_W)
const ebx = resb(UINT32_W)
const ecx = resb(UINT32_W)
const edx = resb(UINT32_W)

const registers: {[types.Register]: types.RegisterConfig} = {
    EAX = {
        width = UINT32_W,
        offset = eax
    },
    
    AX = {
        width = UINT16_W,
        offset = eax
    },

    AL = {
        width = UINT8_W,
        offset = eax
    },

    AH = {
        width = UINT8_W,
        offset = eax + UINT8_W
    },
    
    EBX = {
        width = UINT32_W,
        offset = ebx
    },
        
    BX = {
        width = UINT16_W,
        offset = ebx
    },

    BL = {
        width = UINT8_W,
        offset = ebx
    },

    BH = {
        width = UINT8_W,
        offset = ebx + UINT8_W
    },

    ECX = {
        width = UINT32_W,
        offset = ecx
    },
    
    CX = {
        width = UINT16_W,
        offset = ecx
    },

    CL = {
        width = UINT8_W,
        offset = ecx
    },

    CH = {
        width = UINT8_W,
        offset = ecx + UINT8_W
    },

    EDX = {
        width = UINT32_W,
        offset = edx
    },
        
    DX = {
        width = UINT16_W,
        offset = edx
    },

    DL = {
        width = UINT8_W,
        offset = edx
    },

    DH = {
        width = UINT8_W,
        offset = edx + UINT8_W
    },

    SS = {
        width = UINT16_W,
        offset = resb(UINT16_W)
    },

    DS = {
        width = UINT16_W,
        offset = resb(UINT16_W)
    },

    CS = {
        width = UINT16_W,
        offset = resb(UINT16_W)
    },

    ES = {
        width = UINT16_W,
        offset = resb(UINT16_W)
    },

    FS = {
        width = UINT16_W,
        offset = resb(UINT16_W)
    },

    GS = {
        width = UINT16_W,
        offset = resb(UINT16_W)
    },

    CR3 = {
        width = UINT32_W,
        offset = resb(UINT32_W)
    }
}

return {
    registers = registers,
    regfile_size = math.ceil(bit_index / 8)
}