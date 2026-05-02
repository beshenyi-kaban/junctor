note
    description: "Smoke tests for INTERLOCKING. Run via the EiffelStudio test harness."

class
    TEST_INTERLOCKING

inherit
    EQA_TEST_SET

feature -- Tests

    test_simple_request
        local
            d: DISPATCHER
        do
            create d.make_from_layout ("config/example.layout")
            assert ("set R_W1_E1", d.request_route ("R_W1_E1"))
        end

    test_conflict_blocks_second
        local
            d: DISPATCHER
        do
            create d.make_from_layout ("config/example.layout")
            assert ("first ok", d.request_route ("R_W1_E1"))
            assert ("conflicting blocked",
                    not d.request_route ("R_W1_E2"))
        end

    test_release_then_reuse
        local
            d: DISPATCHER
        do
            create d.make_from_layout ("config/example.layout")
            assert ("ok", d.request_route ("R_W1_E1"))
            d.release_route ("R_W1_E1")
            -- After approach lock elapses, route should be reusable.
            d.set_approach_seconds (1)
            d.tick
            assert ("re-set ok", d.request_route ("R_W1_E1"))
        end

end
