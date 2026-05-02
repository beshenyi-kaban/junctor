note
    description: "Track layout: collection of track elements, signals, and route definitions."

class
    LAYOUT

create
    make

feature {NONE} -- Initialization

    make
        do
            create elements.make (32)
            create signals.make (16)
            create routes.make (16)
        end

feature -- Storage

    elements: HASH_TABLE [TRACK_ELEMENT, STRING]
    signals:  HASH_TABLE [SIGNAL, STRING]
    routes:   HASH_TABLE [ROUTE, STRING]

feature -- Population

    add_track_circuit (a_id: STRING; a_length: REAL_64)
        local
            tc: TRACK_CIRCUIT
        do
            create tc.make (a_id, a_length)
            elements.force (tc, a_id)
        end

    add_point (a_id: STRING; a_length: REAL_64)
        local
            p: POINT_MACHINE
        do
            create p.make (a_id, a_length)
            elements.force (p, a_id)
        end

    add_signal (a_id: STRING)
        local
            s: SIGNAL
        do
            create s.make (a_id)
            signals.force (s, a_id)
        end

    add_route (r: ROUTE)
        do
            routes.force (r, r.id)
        end

feature -- Lookup

    element (eid: STRING): TRACK_ELEMENT
        do
            Result := elements.item (eid)
        end

    signal_for (sid: STRING): SIGNAL
        do
            Result := signals.item (sid)
        end

    route_for (rid: STRING): ROUTE
        do
            Result := routes.item (rid)
        end

end
