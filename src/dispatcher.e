note
    description: "Top-level facade exposed to control panels and dispatcher GUIs."

class
    DISPATCHER

create
    make_from_layout, make

feature {NONE} -- Initialization

    make_from_layout (path: STRING)
        local
            loader: LAYOUT_LOADER
        do
            create loader.make
            layout := loader.load (path)
            create log.make ("/var/log/junctor", 16 * 1024 * 1024)
            create kernel.make (layout, log)
            create mutex.make
        end

    make (a_layout: LAYOUT; a_log: EVENT_LOG)
        do
            layout := a_layout
            log := a_log
            create kernel.make (layout, log)
            create mutex.make
        end

feature -- State

    layout: LAYOUT
    log: EVENT_LOG
    kernel: INTERLOCKING
    mutex: JUNCTOR_MUTEX

feature -- API

    request_route (rid: STRING): BOOLEAN
        do
            mutex.lock
            Result := kernel.request_route (rid)
            mutex.unlock
        end

    release_route (rid: STRING)
        do
            mutex.lock
            kernel.release_route (rid)
            mutex.unlock
        end

    tick
        do
            -- The tick path is read-mostly; we skip the mutex to avoid
            -- starving panel calls. The kernel only mutates internal
            -- timers here.
            kernel.tick
        end

    set_track_occupancy (eid: STRING; occupied: BOOLEAN)
            -- Forwarded from the field I/O scanner.
        do
            mutex.lock
            if attached {TRACK_CIRCUIT} layout.element (eid) as tc then
                tc.set_occupied (occupied)
            elseif attached {POINT_MACHINE} layout.element (eid) as pm then
                pm.set_occupied (occupied)
            end
            mutex.unlock
        end

    set_approach_seconds (s: INTEGER)
        do
            kernel.set_approach_release_seconds (s)
        end

end
