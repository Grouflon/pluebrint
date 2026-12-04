start_definition: *NodeDefinition;

register_base_node_definitions :: ()
{
    start_definition = register_node_definition("start",
        .[
        ],
        .[
            exec_pin(),
        ],
        (compiler: *Compiler)
        {
            execute_out_pin(compiler, 0);
        }
    );

    register_node_definition("print",
        .[
            exec_pin("in"),
            float_pin("number", 1.0),
        ],
        .[
            exec_pin("out"),
        ],
        (compiler: *Compiler)
        {
            evaluate_in_pin(compiler, 1);
            emit_instruction(compiler, .PRINT);
            execute_out_pin(compiler, 0);
        }
    );
    
    register_node_definition("+",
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
        }
    );
}