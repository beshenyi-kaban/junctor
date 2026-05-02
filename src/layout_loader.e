note
    description: "Load a LAYOUT from a flat text file. Format: one record per line, fields colon-separated."
    notes: "Record types:%N%
        %  TC : <id> : <length_m>%N%
        %  PT : <id> : <length_m>%N%
        %  SG : <id>%N%
        %  RT : <route_id> : <entry_sig> : <exit_sig>%N%
        %  RE : <route_id> : <element_id>             (route element)%N%
        %  RP : <route_id> : <point_id> : <N|R>       (point setting)%N%
        %  RF : <route_id> : <point_id> : <N|R>       (flank point)%N%
        %Lines starting with '#' are comments. Blank lines ignored."

class
    LAYOUT_LOADER

create
    make

feature {NONE} -- Initialization

    make
        do
        end

feature -- Loading

    load (path: STRING): LAYOUT
        local
            f: PLAIN_TEXT_FILE
            line: STRING
            l: LAYOUT
        do
            create l.make
            create f.make_open_read (path)
            from f.read_line until f.end_of_file loop
                line := f.last_string.twin
                line.left_adjust
                line.right_adjust
                if line.count > 0 and then line.item (1) /= '#' then
                    process_line (l, line)
                end
                f.read_line
            end
            f.close
            Result := l
        end

feature {NONE} -- Implementation

    process_line (l: LAYOUT; line: STRING)
        local
            parts: LIST [STRING]
            kind: STRING
        do
            parts := line.split (':')
            across parts as p loop
                p.item.left_adjust
                p.item.right_adjust
            end
            if parts.count >= 2 then
                kind := parts.i_th (1)
                if kind.is_equal ("TC") and parts.count >= 3 then
                    l.add_track_circuit (parts.i_th (2), parts.i_th (3).to_real_64)
                elseif kind.is_equal ("PT") and parts.count >= 3 then
                    l.add_point (parts.i_th (2), parts.i_th (3).to_real_64)
                elseif kind.is_equal ("SG") then
                    l.add_signal (parts.i_th (2))
                elseif kind.is_equal ("RT") and parts.count >= 4 then
                    create_route (l, parts.i_th (2), parts.i_th (3), parts.i_th (4))
                elseif kind.is_equal ("RE") and parts.count >= 3 then
                    if attached l.route_for (parts.i_th (2)) as r then
                        r.add_element (parts.i_th (3))
                    end
                elseif kind.is_equal ("RP") and parts.count >= 4 then
                    if attached l.route_for (parts.i_th (2)) as r then
                        r.require_point (parts.i_th (3), pos_of (parts.i_th (4)))
                    end
                elseif kind.is_equal ("RF") and parts.count >= 4 then
                    if attached l.route_for (parts.i_th (2)) as r then
                        r.require_flank (parts.i_th (3), pos_of (parts.i_th (4)))
                    end
                end
            end
        end

    create_route (l: LAYOUT; rid, ent, exi: STRING)
        local
            r: ROUTE
        do
            create r.make (rid, ent, exi)
            l.add_route (r)
        end

    pos_of (s: STRING): INTEGER
        do
            if s.is_equal ("R") then
                Result := 1   -- POINT_MACHINE.position_reverse
            else
                Result := 0   -- POINT_MACHINE.position_normal
            end
        end

end
