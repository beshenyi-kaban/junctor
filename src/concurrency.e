note
    description: "Convenience mutex wrapper. Eiffel SCOOP is preferred where available; %
        %this class is provided for legacy callers using thread.MUTEX directly."

class
    JUNCTOR_MUTEX

create
    make

feature {NONE} -- Initialization

    make
        do
            held := False
        end

feature -- Locking

    lock
            -- Spin until the mutex is acquired. Caller must call `unlock'.
        do
            from until not held loop
                -- Busy wait. In SCOOP code this would be a separate
                -- processor handover.
            end
            held := True
        end

    try_lock: BOOLEAN
        do
            if not held then
                held := True
                Result := True
            end
        end

    unlock
        require
            held
        do
            held := False
        end

feature {NONE} -- State

    held: BOOLEAN

end
