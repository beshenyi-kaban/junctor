note
    description: "Aggregator over track-circuit detector inputs. Computes train movements %
        %(entries, exits) by diffing successive scans."

class
    TRAIN_DETECTION

create
    make

feature {NONE} -- Initialization

    make (a_layout: LAYOUT; a_log: EVENT_LOG)
        do
            layout := a_layout
            log := a_log
            create previous.make (32)
        end

feature -- State

    layout: LAYOUT
    log: EVENT_LOG
    previous: HASH_TABLE [BOOLEAN, STRING]

feature -- Scan

    scan
            -- Compare current occupancy with previous snapshot, log
            -- transitions, then update the snapshot.
        local
            was_occ: BOOLEAN
            now_occ: BOOLEAN
        do
            across layout.elements as e loop
                now_occ := e.item.is_occupied
                was_occ := previous.item (e.key)
                if now_occ /= was_occ then
                    if now_occ then
                        log.info ("train entered " + e.key)
                    else
                        log.info ("train cleared " + e.key)
                    end
                end
                previous.force (now_occ, e.key)
            end
        end

end
