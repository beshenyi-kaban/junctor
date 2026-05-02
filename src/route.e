note
    description: "A route from an entrance signal to an exit signal, traversing a sequence of track elements."
    notes: "Two routes conflict if they share any track element OR if any %
        %point in either route would need to be in incompatible positions. %
        %Flank-protection points are listed separately."

class
    ROUTE

create
    make

feature {NONE} -- Initialization

    make (a_id: STRING; a_entry, a_exit: STRING)
        do
            id := a_id
            entry_signal_id := a_entry
            exit_signal_id := a_exit
            create elements.make (8)
            create point_settings.make (4)
            create flank_points.make (4)
            is_set := False
            is_locked := False
        end

feature -- Identity

    id: STRING
    entry_signal_id: STRING
    exit_signal_id: STRING

feature -- Composition

    elements: ARRAYED_LIST [STRING]
            -- Ordered list of track-element ids the route traverses,
            -- from entry to exit (inclusive of both).

    point_settings: HASH_TABLE [INTEGER, STRING]
            -- For each point in `elements', required position
            -- (POINT_MACHINE.position_normal or .position_reverse).

    flank_points: HASH_TABLE [INTEGER, STRING]
            -- Additional points that must be locked for flank protection.

    add_element (eid: STRING)
        do
            elements.extend (eid)
        end

    require_point (pid: STRING; pos: INTEGER)
        do
            point_settings.force (pos, pid)
        end

    require_flank (pid: STRING; pos: INTEGER)
        do
            flank_points.force (pos, pid)
        end

feature -- State

    is_set: BOOLEAN
            -- Has the route been "set" (points moved, locks taken)?

    is_locked: BOOLEAN
            -- Is the route locked against changes (signal cleared)?

    mark_set
        do
            is_set := True
        end

    mark_locked
        do
            is_locked := True
        end

    mark_released
        do
            is_set := False
            is_locked := False
        end

feature -- Conflict detection

    conflicts_with (other: ROUTE): BOOLEAN
            -- Two routes conflict if they share any track element.
        require
            other /= Void
        local
            i, j: INTEGER
        do
            from i := 1 until i > elements.count or Result loop
                from j := 1 until j > other.elements.count or Result loop
                    if elements.i_th (i) = other.elements.i_th (j) then
                        Result := True
                    end
                    j := j + 1
                end
                i := i + 1
            end
        end

end
