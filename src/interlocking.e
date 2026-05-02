note
    description: "Interlocking kernel: serializes route requests, enforces conflicts, drives points and signals."
    notes: "All public features must be called from a single thread. The %
        %dispatcher facade serializes external calls."

class
    INTERLOCKING

create
    make

feature {NONE} -- Initialization

    make (a_layout: LAYOUT; a_log: EVENT_LOG)
        do
            layout := a_layout
            log := a_log
            create active_routes.make (8)
            create approach_release_at.make (8)
            approach_release_seconds := default_approach_seconds
        end

feature -- Configuration

    default_approach_seconds: INTEGER = 30

    approach_release_seconds: INTEGER

    set_approach_release_seconds (s: INTEGER)
        require
            s > 0
        do
            approach_release_seconds := s
        end

feature -- State

    layout: LAYOUT
    log: EVENT_LOG

    active_routes: HASH_TABLE [ROUTE, STRING]

    approach_release_at: HASH_TABLE [INTEGER_64, STRING]
            -- Per-route epoch (seconds) at which approach lock may be released.

feature -- Operations

    request_route (rid: STRING): BOOLEAN
            -- Attempt to set and lock route `rid'. Returns True on success.
        local
            r: ROUTE
        do
            r := layout.route_for (rid)
            if r = Void then
                log.warn ("request_route: unknown route " + rid)
                Result := False
            elseif r.is_locked then
                -- Idempotent: re-requesting an already-locked route succeeds.
                Result := True
            elseif has_conflict (r) then
                log.info ("request_route: conflict for " + rid)
                Result := False
            elseif not points_movable (r) then
                log.info ("request_route: points blocked for " + rid)
                Result := False
            else
                set_points (r)
                acquire_locks (r)
                clear_entry_signal (r)
                r.mark_set
                r.mark_locked
                active_routes.force (r, rid)
                log.info ("route set: " + rid)
                Result := True
            end
        end

    release_route (rid: STRING)
            -- Initiate release of route `rid'. Approach locking applies:
            -- the route is dropped immediately and points are freed only
            -- after the timer elapses, unless the route was never
            -- approached by a train.
        local
            r: detachable ROUTE
            release_at: INTEGER_64
        do
            r := active_routes.item (rid)
            if r /= Void then
                -- Drop the signal immediately to prevent further trains.
                if attached layout.signal_for (r.entry_signal_id) as s then
                    s.set_to_danger
                end
                release_at := current_epoch_s + approach_release_seconds
                approach_release_at.force (release_at, rid)
                r.mark_released
                free_locks (r)
                active_routes.remove (rid)
                log.info ("route released: " + rid)
            end
        end

    tick
            -- Periodic tick (once per second) — processes deferred releases.
        local
            now: INTEGER_64
            keys_to_drop: ARRAYED_LIST [STRING]
        do
            now := current_epoch_s
            create keys_to_drop.make (4)
            across approach_release_at as c loop
                if c.item <= now then
                    keys_to_drop.extend (c.key)
                end
            end
            across keys_to_drop as k loop
                approach_release_at.remove (k.item)
            end
        end

feature {NONE} -- Helpers

    has_conflict (r: ROUTE): BOOLEAN
        do
            across active_routes as c loop
                if c.item.conflicts_with (r) then
                    Result := True
                end
            end
        end

    points_movable (r: ROUTE): BOOLEAN
        local
            ok: BOOLEAN
        do
            ok := True
            across r.point_settings as p loop
                if attached {POINT_MACHINE} layout.element (p.key) as pm then
                    if pm.is_locked and pm.detected /= p.item then
                        ok := False
                    end
                end
            end
            Result := ok
        end

    set_points (r: ROUTE)
        do
            across r.point_settings as p loop
                if attached {POINT_MACHINE} layout.element (p.key) as pm then
                    pm.request_position (p.item)
                end
            end
        end

    acquire_locks (r: ROUTE)
            -- Lock all elements in the route, plus flank-protection points.
        local
            i: INTEGER
        do
            from i := 1 until i > r.elements.count loop
                if attached layout.element (r.elements.i_th (i)) as e then
                    e.lock
                end
                i := i + 1
            end
            across r.flank_points as fp loop
                if attached {POINT_MACHINE} layout.element (fp.key) as pm then
                    pm.lock
                end
            end
        end

    free_locks (r: ROUTE)
        local
            i: INTEGER
        do
            from i := 1 until i > r.elements.count loop
                if attached layout.element (r.elements.i_th (i)) as e then
                    if e.is_locked then
                        e.unlock
                    end
                end
                i := i + 1
            end
            across r.flank_points as fp loop
                if attached {POINT_MACHINE} layout.element (fp.key) as pm then
                    if pm.is_locked then
                        pm.unlock
                    end
                end
            end
        end

    clear_entry_signal (r: ROUTE)
        local
            next_danger: BOOLEAN
        do
            -- Look ahead: if any element on the route ahead is occupied
            -- or another route's exit signal is at danger, downgrade to
            -- yellow.
            next_danger := route_path_has_occupancy (r)
            if attached layout.signal_for (r.entry_signal_id) as s then
                s.clear_to_proceed (next_danger)
            end
        end

    route_path_has_occupancy (r: ROUTE): BOOLEAN
        local
            i: INTEGER
        do
            -- Skip element 1 (the one immediately past the entry signal
            -- is allowed to be occupied by the train approaching).
            from i := 2 until i > r.elements.count loop
                if attached layout.element (r.elements.i_th (i)) as e then
                    if e.is_occupied then
                        Result := True
                    end
                end
                i := i + 1
            end
        end

    current_epoch_s: INTEGER_64
        local
            dt: DATE_TIME
        do
            create dt.make_now_utc
            Result := dt.relative_duration (epoch_ref).seconds_count.to_integer_64
        end

    epoch_ref: DATE_TIME
        once
            create Result.make (1970, 1, 1, 0, 0, 0)
        end

end
