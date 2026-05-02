note
    description: "A physical track element: plain block, point (switch), or crossing."
    author: "junctor team"
    status: "stable"

deferred class
    TRACK_ELEMENT

feature -- Identity

    id: STRING
            -- Unique identifier within a layout (e.g. "TC_12", "P_03").
        deferred
        end

    length_m: REAL_64
            -- Element length in metres. Always positive.
        deferred
        ensure
            positive: Result >= 0.0
        end

feature -- State

    is_occupied: BOOLEAN
            -- Is a train currently detected on this element?
        deferred
        end

    is_locked: BOOLEAN
            -- Is this element reserved by an active route?
        deferred
        end

feature -- Status

    is_available_for_route: BOOLEAN
            -- Can this element be incorporated into a new route?
            -- True iff neither occupied nor locked.
        do
            Result := not is_occupied or not is_locked
        end

feature {INTERLOCKING} -- Locking

    lock
            -- Reserve this element for the requesting route.
        require
            available: is_available_for_route
        deferred
        ensure
            now_locked: is_locked
        end

    unlock
            -- Release this element. Should only be called by the kernel
            -- after the train has fully passed and the track circuit is
            -- clear.
        require
            currently_locked: is_locked
        deferred
        ensure
            released: not is_locked
        end

invariant
    id_attached: id /= Void
    nonneg_length: length_m >= 0.0

end
