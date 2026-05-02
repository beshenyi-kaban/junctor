note
    description: "Point (switch) — two-position movable element. Normal = main line, Reverse = diverging."
    notes: "Detection is by point detector contacts. A point is %"in correspondence%" %
        %when commanded position equals detected position."

class
    POINT_MACHINE

inherit
    TRACK_ELEMENT
        redefine
            is_occupied, is_locked, lock, unlock
        end

create
    make

feature {NONE} -- Initialization

    make (a_id: STRING; a_length: REAL_64)
        do
            id := a_id
            length_m := a_length
            commanded := position_normal
            detected := position_normal
        end

feature -- Constants

    position_normal:  INTEGER = 0
    position_reverse: INTEGER = 1
    position_unknown: INTEGER = 2

    move_timeout_s: INTEGER = 8
            -- Time allowed for a point to move and reach correspondence.

feature -- Identity

    id: STRING
    length_m: REAL_64

feature -- Position

    commanded: INTEGER
    detected: INTEGER

    in_correspondence: BOOLEAN
        do
            Result := commanded = detected and detected /= position_unknown
        end

    request_position (p: INTEGER)
            -- Command the point to move to `p'. Has no effect if the
            -- point is locked by an active route.
        require
            valid: p = position_normal or p = position_reverse
        do
            if not is_locked then
                commanded := p
                -- Simulate the contactor: in production this would be a
                -- relay output and the detected feedback comes from the
                -- field a few seconds later.
                detected := p
            end
        end

feature -- State

    is_occupied: BOOLEAN
        do
            Result := occupied_flag
        end

    is_locked: BOOLEAN
        do
            Result := lock_count > 0
        end

    set_occupied (v: BOOLEAN)
        do
            occupied_flag := v
        end

feature {INTERLOCKING} -- Locking

    lock
            -- Increment the lock count. A point may be referenced by a
            -- route and additionally flank-protected by another, so we
            -- keep a counter rather than a boolean.
        do
            lock_count := lock_count + 1
        end

    unlock
        do
            lock_count := lock_count - 1
            if lock_count < 0 then
                lock_count := 0
            end
        end

feature {NONE} -- Implementation

    occupied_flag: BOOLEAN
    lock_count: INTEGER

invariant
    valid_commanded: commanded = position_normal or commanded = position_reverse
    nonneg_lock: lock_count >= 0

end
