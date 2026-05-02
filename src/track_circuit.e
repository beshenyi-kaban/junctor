note
    description: "Plain track circuit (block) — a length of track with a single occupancy detector."

class
    TRACK_CIRCUIT

inherit
    TRACK_ELEMENT
        redefine
            is_occupied, is_locked, lock, unlock
        end

create
    make

feature {NONE} -- Initialization

    make (a_id: STRING; a_length: REAL_64)
        require
            a_id /= Void
            a_length > 0.0
        do
            id := a_id
            length_m := a_length
            occupied_flag := False
            locked_flag := False
        end

feature -- Identity

    id: STRING

    length_m: REAL_64

feature -- Detector input

    set_occupied (v: BOOLEAN)
            -- Called from the track-circuit relay scan. The detector
            -- input is debounced upstream; we trust it here.
        do
            occupied_flag := v
        end

feature -- State

    is_occupied: BOOLEAN
        do
            Result := occupied_flag
        end

    is_locked: BOOLEAN
        do
            Result := locked_flag
        end

feature {INTERLOCKING} -- Locking

    lock
        do
            locked_flag := True
        end

    unlock
        do
            -- Release lock first so the route teardown can proceed even
            -- if the detector is briefly bouncing during clear-out.
            locked_flag := False
            occupied_flag := False
        end

feature {NONE} -- Implementation

    occupied_flag: BOOLEAN
    locked_flag: BOOLEAN

end
