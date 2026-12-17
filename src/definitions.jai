start_definition: *NodeDefinition;

register_base_node_definitions :: ()
{
    start_definition = register_node_definition("Start",
        (d: *NodeDefinition)
        {
            exec_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            compile_out_pin(c, 0);
        }
    );

    register_node_definition("Branch",
        (d: *NodeDefinition)
        {
            exec_pin(d, .IN);
            bool_pin(d, .IN, "condition");

            exec_pin(d, .OUT, "true");
            exec_pin(d, .OUT, "false");
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 1);
            else_jump_address: = emit_jump_instruction(c, .JUMP_IF_FALSE);
            compile_out_pin(c, 0);
            end_jump_address: = emit_jump_instruction(c, .JUMP);
            patch_jump(c, else_jump_address);
            compile_out_pin(c, 1);
            patch_jump(c, end_jump_address);
        },
        "Flow Control",
        .[ "if", "else" ]
    );

    register_node_definition("While",
        (d: *NodeDefinition)
        {
            exec_pin(d, .IN, "");
            bool_pin(d, .IN, "condition");

            exec_pin(d, .OUT, "do");
            exec_pin(d, .OUT, "then");
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            loop_begin: = chunk_top(c);
            evaluate_in_pin(c, 1);
            condition_jump: = emit_jump_instruction(c, .JUMP_IF_FALSE);
            compile_out_pin(c, 0);
            emit_jump_instruction(c, .JUMP, loop_begin);
            patch_jump(c, condition_jump);
            compile_out_pin(c, 1);
        },
        "Flow Control",
        .[]
    );

    register_node_definition("Print",
        (d: *NodeDefinition)
        {
            exec_pin(d, .IN, "in");
            wildcard_pin(d, .IN, "value");

            exec_pin(d, .OUT, "out");
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 1);
            emit_instruction(c, .PRINT);
            compile_out_pin(c, 0);
        },
        "",
        .[ "log" ]
    );

    register_float_functions();
    register_int_functions();
    register_bool_functions();
    register_string_functions();
}

register_float_functions :: ()
{
    register_node_definition("Add",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);
        
            float_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .ADD);
        },
        "Math",
        .[ "+" ]
    );

    register_node_definition("Subtract",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            float_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .SUBTRACT);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Multiply",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            float_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .MULTIPLY);
        },
        "Math",
        .[ "*" ]
    );

    register_node_definition("Divide",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            float_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .DIVIDE);
        },
        "Math",
        .[ "/" ]
    );

    register_node_definition("Negate",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);

            float_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            emit_instruction(c, .NEGATE);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Is Equal",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .EQUAL);
        },
        "Math",
        .[ "==", "=" ]
    );

    register_node_definition("Is Less",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .LESS);
        },
        "Math",
        .[ "<" ]
    );

    register_node_definition("Is Less or Equal",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .GREATER);
            emit_instruction(c, .NOT);
        },
        "Math",
        .[ "<=" ]
    );

    register_node_definition("Is Greater",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .GREATER);
        },
        "Math",
        .[ ">" ]
    );

    register_node_definition("Is Greater or Equal",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);
            float_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .LESS);
            emit_instruction(c, .NOT);
        },
        "Math",
        .[ ">=" ]
    );

    register_node_definition("To float",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);

            float_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            emit_instruction(c, .CAST, ValueType.FLOAT.(u8));
        },
        "Cast",
        .[ "cast" ]
    );

    register_node_definition("Float Literal",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);

            float_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
        },
        "Variable",
        .[ "Float Value" ]
    );
}

register_int_functions :: ()
{
    register_node_definition("Add",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            int_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .ADD);
        },
        "Math",
        .[ "+" ]
    );

    register_node_definition("Subtract",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            int_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .SUBTRACT);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Multiply",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            int_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .MULTIPLY);
        },
        "Math",
        .[ "*" ]
    );

    register_node_definition("Divide",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            int_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .DIVIDE);
        },
        "Math",
        .[ "/" ]
    );

    register_node_definition("Negate",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);

            int_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            emit_instruction(c, .NEGATE);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Is Equal",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .EQUAL);
        },
        "Math",
        .[ "==", "=" ]
    );

    register_node_definition("Is Less",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .LESS);
        },
        "Math",
        .[ "<" ]
    );

    register_node_definition("Is Less or Equal",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .GREATER);
            emit_instruction(c, .NOT);
        },
        "Math",
        .[ "<=" ]
    );

    register_node_definition("Is Greater",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .GREATER);
        },
        "Math",
        .[ ">" ]
    );

    register_node_definition("Is Greater or Equal",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);
            int_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .LESS);
            emit_instruction(c, .NOT);
        },
        "Math",
        .[ ">=" ]
    );

    register_node_definition("To int",
        (d: *NodeDefinition)
        {
            float_pin(d, .IN);

            int_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            emit_instruction(c, .CAST, ValueType.INTEGER.(u8));
        },
        "Cast",
        .[ "cast" ]
    );

    register_node_definition("Int Literal",
        (d: *NodeDefinition)
        {
            int_pin(d, .IN);

            int_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
        },
        "Variable",
        .[ "Int Value" ]
    );
}

register_bool_functions :: ()
{
    register_node_definition("Not",
        (d: *NodeDefinition)
        {
            bool_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            emit_instruction(c, .NOT);
        },
        "Math",
        .[ "!" ]
    );

    register_node_definition("And",
        (d: *NodeDefinition)
        {
            bool_pin(d, .IN);
            bool_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            first_operand_jump: = emit_jump_instruction(c, .JUMP_IF_FALSE);
            evaluate_in_pin(c, 1);
            second_operand_jump: = emit_jump_instruction(c, .JUMP);
            patch_jump(c, first_operand_jump);
            exit_false: = emit_instruction(c, .FALSE);
            patch_jump(c, second_operand_jump);
        },
        "Math",
        .[ "&&" ]
    );

    register_node_definition("Or",
        (d: *NodeDefinition)
        {
            bool_pin(d, .IN);
            bool_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            emit_jump_instruction(c, .JUMP_IF_FALSE, 4);
            emit_instruction(c, .TRUE);
            second_operand_jump: = emit_jump_instruction(c, .JUMP);
            evaluate_in_pin(c, 1);
            patch_jump(c, second_operand_jump);
        },
        "Math",
        .[ "||" ]
    );

    register_node_definition("Bool Literal",
        (d: *NodeDefinition)
        {
            bool_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
        },
        "Variable",
        .[ "Bool Value" ]
    );
}

register_string_functions :: ()
{
    register_node_definition("Concatenate",
        (d: *NodeDefinition)
        {
            string_pin(d, .IN);
            string_pin(d, .IN);

            string_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .ADD);
        },
        "String",
        .[ "Add", "+" ]
    );

    register_node_definition("Is Equal",
        (d: *NodeDefinition)
        {
            string_pin(d, .IN);
            string_pin(d, .IN);

            bool_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
            evaluate_in_pin(c, 1);
            emit_instruction(c, .EQUAL);
        },
        "String",
        .[ "==", "=" ]
    );

    register_node_definition("String Literal",
        (d: *NodeDefinition)
        {
            string_pin(d, .IN);

            string_pin(d, .OUT);
        },
        (c: *Compiler, d: *NodeDefinition)
        {
            evaluate_in_pin(c, 0);
        },
        "Variable",
        .[ "String Value" ]
    );
}

SetGlobalDefinition :: struct
{
    #as using base: NodeDefinition;
    type = type_info(SetGlobalDefinition);

    variable_name: StringHash;
    variable_default_value: Value;

    add_pins = (d: *NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        exec_pin(d, .IN);
        value_pin(d, .IN, "value", definition.variable_default_value);

        exec_pin(d, .OUT);
    }

    compile = (c: *Compiler, d:*NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        name_index: = get_or_add_constant(c.chunk, string_value(definition.variable_name.str, c.gcobject_repository));
        evaluate_in_pin(c, 1);
        emit_instruction(c, .SET_GLOBAL, name_index);
        compile_out_pin(c, 0);
    }
}

GetGlobalDefinition :: struct
{
    #as using base: NodeDefinition;
    type = type_info(SetGlobalDefinition);

    variable_name: StringHash;
    variable_default_value: Value;

    add_pins = (d: *NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        value_pin(d, .OUT, "", definition.variable_default_value);
    }

    compile = (c: *Compiler, d:*NodeDefinition)
    {
        definition: = d.(*SetGlobalDefinition);

        name_index: = get_or_add_constant(c.chunk, string_value(definition.variable_name.str, c.gcobject_repository));
        emit_instruction(c, .GET_GLOBAL, name_index);
    }
}

register_globals_definitions :: (graph: *Graph)
{
    for *variable: graph.globals
    {
        reset_variable_definitions(graph, variable);
    }
}

reset_variable_definitions :: (graph: *Graph, variable: *Variable)
{
    old_set_definition: = variable.set_definition;
    old_get_definition: = variable.get_definition;

    if old_set_definition != null
    {
        assert(old_get_definition != null);
        unregister_node_definition(old_set_definition);
        unregister_node_definition(old_get_definition);
    }

    constant: = get_constant(graph, variable.constant_index);
    assert(constant != null);

    set: = New(SetGlobalDefinition);
    set.variable_name = variable.name;
    set.variable_default_value = constant.*;
    register_node_definition(tprint("Set %", variable.name.str), set);
    variable.set_definition = set;

    get: = New(GetGlobalDefinition);
    get.variable_name = variable.name;
    get.variable_default_value = constant.*;
    register_node_definition(tprint("Get %", variable.name.str), get);
    variable.get_definition = get;

    if old_set_definition != null
    {
        for node: graph.nodes
        {
            if node.definition_id == old_set_definition.id
            {
                node.definition_id = set.id;
                refresh_data_cache(node);
                mark_draw_cache_dirty(node);
            }
            else if node.definition_id == old_get_definition.id
            {
                node.definition_id = get.id;
                refresh_data_cache(node);
                mark_draw_cache_dirty(node);
            }
        }

        shutdown_node_definition(old_set_definition);
        free(old_set_definition);

        shutdown_node_definition(old_get_definition);
        free(old_get_definition);
    }
}