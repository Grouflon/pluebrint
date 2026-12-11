start_definition: *NodeDefinition;

register_base_node_definitions :: ()
{
    start_definition = register_node_definition("Start",
        .[
        ],
        .[
            exec_pin(),
        ],
        (compiler: *Compiler)
        {
            compile_out_pin(compiler, 0);
        },
    );

    register_node_definition("Branch",
        .[
            exec_pin(""),
            bool_pin("condition"),
        ],
        .[
            exec_pin("true"),
            exec_pin("false"),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 1);
            else_jump_address: = emit_jump_instruction(compiler, .JUMP_IF_FALSE);
            compile_out_pin(compiler, 0);
            end_jump_address: = emit_jump_instruction(compiler, .JUMP);
            patch_jump(compiler, else_jump_address);
            compile_out_pin(compiler, 1);
            patch_jump(compiler, end_jump_address);
        },
        "Flow Control",
        .[ "if", "else" ]
    );

    register_node_definition("While",
        .[
            exec_pin(""),
            bool_pin("condition"),
        ],
        .[
            exec_pin("finished"),
            exec_pin("body"),
        ],
        (compiler: *Compiler)
        {
            loop_begin: = chunk_top(compiler);
            evaluate_in_pin(compiler, 1);
            condition_jump: = emit_jump_instruction(compiler, .JUMP_IF_FALSE);
            compile_out_pin(compiler, 1);
            emit_jump_instruction(compiler, .JUMP, loop_begin);
            patch_jump(compiler, condition_jump);
            compile_out_pin(compiler, 0);
        },
        "Flow Control",
        .[]
    );

    register_node_definition("Print",
        .[
            exec_pin("in"),
            wildcard_pin("value"),
        ],
        .[
            exec_pin("out"),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .PRINT);
            compile_out_pin(compiler, 0);
        },
        "",
        .[ "log" ]
    );

    register_node_definition("Get Index",
        .[
        ],
        .[
            int_pin("out"),
        ],
        (compiler: *Compiler)
        {
            name_index: = get_or_add_constant(compiler.chunk, string_value("index", compiler.gcobject_repository));
            emit_instruction(compiler, .GET_GLOBAL, name_index);
        },
        "",
        .[ "" ]
    );

    register_node_definition("Set Index",
        .[
            exec_pin(""),
            int_pin("value"),
        ],
        .[
            exec_pin(""),
        ],
        (compiler: *Compiler)
        {
            name_index: = get_or_add_constant(compiler.chunk, string_value("index", compiler.gcobject_repository));
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .SET_GLOBAL, name_index);
            compile_out_pin(compiler, 0);
        },
        "",
        .[ "" ]
    );

    register_float_functions();
    register_int_functions();
    register_bool_functions();
    register_string_functions();
}

register_float_functions :: ()
{
    register_node_definition("Add",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .ADD);
        },
        "Math",
        .[ "+" ]
    );

    register_node_definition("Subtract",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .SUBTRACT);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Multiply",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .MULTIPLY);
        },
        "Math",
        .[ "*" ]
    );

    register_node_definition("Divide",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .DIVIDE);
        },
        "Math",
        .[ "/" ]
    );

    register_node_definition("Negate",
        .[
            float_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            emit_instruction(compiler, .NEGATE);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Is Equal",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .EQUAL);
        },
        "Math",
        .[ "==", "=" ]
    );

    register_node_definition("Is Less",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .LESS);
        },
        "Math",
        .[ "<" ]
    );

    register_node_definition("Is Less or Equal",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .GREATER);
            emit_instruction(compiler, .NOT);
        },
        "Math",
        .[ "<=" ]
    );

    register_node_definition("Is Greater",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .GREATER);
        },
        "Math",
        .[ ">" ]
    );

    register_node_definition("Is Greater or Equal",
        .[
            float_pin(),
            float_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .LESS);
            emit_instruction(compiler, .NOT);
        },
        "Math",
        .[ ">=" ]
    );

    register_node_definition("To float",
        .[
            int_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            emit_instruction(compiler, .CAST, ValueType.FLOAT.(u8));
        },
        "Cast",
        .[ "cast" ]
    );

    register_node_definition("Float Literal",
        .[
            float_pin(),
        ],
        .[
            float_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
        },
        "Variable",
        .[ "Float Value" ]
    );
}

register_int_functions :: ()
{
    register_node_definition("Add",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            int_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .ADD);
        },
        "Math",
        .[ "+" ]
    );

    register_node_definition("Subtract",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            int_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .SUBTRACT);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Multiply",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            int_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .MULTIPLY);
        },
        "Math",
        .[ "*" ]
    );

    register_node_definition("Divide",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            int_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .DIVIDE);
        },
        "Math",
        .[ "/" ]
    );

    register_node_definition("Negate",
        .[
            int_pin(),
        ],
        .[
            int_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            emit_instruction(compiler, .NEGATE);
        },
        "Math",
        .[ "-" ]
    );

    register_node_definition("Is Equal",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .EQUAL);
        },
        "Math",
        .[ "==", "=" ]
    );

    register_node_definition("Is Less",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .LESS);
        },
        "Math",
        .[ "<" ]
    );

    register_node_definition("Is Less or Equal",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .GREATER);
            emit_instruction(compiler, .NOT);
        },
        "Math",
        .[ "<=" ]
    );

    register_node_definition("Is Greater",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .GREATER);
        },
        "Math",
        .[ ">" ]
    );

    register_node_definition("Is Greater or Equal",
        .[
            int_pin(),
            int_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .LESS);
            emit_instruction(compiler, .NOT);
        },
        "Math",
        .[ ">=" ]
    );

    register_node_definition("To int",
        .[
            float_pin(),
        ],
        .[
            int_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            emit_instruction(compiler, .CAST, ValueType.INTEGER.(u8));
        },
        "Cast",
        .[ "cast" ]
    );

    register_node_definition("Int Literal",
        .[
            int_pin(),
        ],
        .[
            int_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
        },
        "Variable",
        .[ "Int Value" ]
    );
}

register_bool_functions :: ()
{
    register_node_definition("Not",
        .[
            bool_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            emit_instruction(compiler, .NOT);
        },
        "Math",
        .[ "!" ]
    );

    register_node_definition("And",
        .[
            bool_pin(),
            bool_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            first_operand_jump: = emit_jump_instruction(compiler, .JUMP_IF_FALSE);
            evaluate_in_pin(compiler, 1);
            second_operand_jump: = emit_jump_instruction(compiler, .JUMP);
            patch_jump(compiler, first_operand_jump);
            exit_false: = emit_instruction(compiler, .FALSE);
            patch_jump(compiler, second_operand_jump);
        },
        "Math",
        .[ "&&" ]
    );

    register_node_definition("Or",
        .[
            bool_pin(),
            bool_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            emit_jump_instruction(compiler, .JUMP_IF_FALSE, 4);
            emit_instruction(compiler, .TRUE);
            second_operand_jump: = emit_jump_instruction(compiler, .JUMP);
            evaluate_in_pin(compiler, 1);
            patch_jump(compiler, second_operand_jump);
        },
        "Math",
        .[ "||" ]
    );

    register_node_definition("Bool Literal",
        .[
            bool_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
        },
        "Variable",
        .[ "Bool Value" ]
    );
}

register_string_functions :: ()
{
    register_node_definition("Concatenate",
        .[
            string_pin(),
            string_pin(),
        ],
        .[
            string_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .ADD);
        },
        "String",
        .[ "Add", "+" ]
    );

    register_node_definition("Is Equal",
        .[
            string_pin(),
            string_pin(),
        ],
        .[
            bool_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .EQUAL);
        },
        "String",
        .[ "==", "=" ]
    );

    register_node_definition("String Literal",
        .[
            string_pin(),
        ],
        .[
            string_pin(),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 0);
        },
        "Variable",
        .[ "String Value" ]
    );
}