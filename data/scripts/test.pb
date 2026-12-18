{
	"constants": [
		{
			"id": 0,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 1,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 2,
			"value": {
				"type": "STRING",
				"value": "DONE"
			}
		},
		{
			"id": 3,
			"value": {
				"type": "INTEGER",
				"value": 1
			}
		},
		{
			"id": 4,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 5,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 6,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 7,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 8,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 9,
			"value": {
				"type": "INTEGER",
				"value": 10
			}
		},
		{
			"id": 10,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 11,
			"value": {
				"type": "BOOL",
				"value": false
			}
		},
		{
			"id": 12,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		},
		{
			"id": 13,
			"value": {
				"type": "INTEGER",
				"value": 0
			}
		}
	],
	"globals": [
		{
			"constant_index": 0,
			"name": "index"
		}
	],
	"nodes": [
		{
			"id": 0,
			"value": {
				"definition_id": 3276500972,
				"first_in_pin": 0,
				"first_out_pin": 2,
				"id": 0,
				"position": [
					45.711548,
					18.683842
				]
			}
		},
		{
			"id": 1,
			"value": {
				"definition_id": 1037814179,
				"first_in_pin": 3,
				"first_out_pin": 18,
				"id": 1,
				"position": [
					43.25,
					35.6875
				]
			}
		},
		{
			"id": 3,
			"value": {
				"definition_id": 760756947,
				"first_in_pin": -1,
				"first_out_pin": 9,
				"id": 3,
				"position": [
					6.836544,
					19.996342
				]
			}
		},
		{
			"id": 4,
			"value": {
				"definition_id": 2786141184,
				"first_in_pin": 10,
				"first_out_pin": 11,
				"id": 4,
				"position": [
					45.874046,
					11.621342
				]
			}
		},
		{
			"id": 5,
			"value": {
				"definition_id": 3276500972,
				"first_in_pin": 13,
				"first_out_pin": 15,
				"id": 5,
				"position": [
					31.47049,
					35.468925
				]
			}
		},
		{
			"id": 6,
			"value": {
				"definition_id": 532392072,
				"first_in_pin": -1,
				"first_out_pin": 7,
				"id": 6,
				"position": [
					5.25,
					34.1875
				]
			}
		},
		{
			"id": 7,
			"value": {
				"definition_id": 1482207608,
				"first_in_pin": 8,
				"first_out_pin": 16,
				"id": 7,
				"position": [
					35.364082,
					25.068678
				]
			}
		},
		{
			"id": 9,
			"value": {
				"definition_id": 766241647,
				"first_in_pin": 24,
				"first_out_pin": 26,
				"id": 9,
				"position": [
					15.486546,
					20.308842
				]
			}
		},
		{
			"id": 11,
			"value": {
				"definition_id": 730643783,
				"first_in_pin": 29,
				"first_out_pin": 31,
				"id": 11,
				"position": [
					12.911356,
					27.35231
				]
			}
		}
	],
	"pins": [
		{
			"id": 0,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "in",
					"type": "NONE"
				},
				"id": 0,
				"next_pin": 1,
				"next_target_pin": -1,
				"node": 0,
				"target_pin": 27
			}
		},
		{
			"id": 1,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "WILDCARD",
					"name": "value",
					"type": "NONE"
				},
				"id": 1,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 0,
				"target_pin": 11
			}
		},
		{
			"id": 2,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "out",
					"type": "NONE"
				},
				"id": 2,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 0,
				"target_pin": -1
			}
		},
		{
			"id": 3,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "",
					"type": "NONE"
				},
				"id": 3,
				"next_pin": 17,
				"next_target_pin": -1,
				"node": 1,
				"target_pin": 15
			}
		},
		{
			"id": 7,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "INTEGER"
				},
				"id": 7,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 6,
				"target_pin": 29
			}
		},
		{
			"id": 8,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "INTEGER"
				},
				"id": 8,
				"next_pin": 12,
				"next_target_pin": 14,
				"node": 7,
				"target_pin": 7
			}
		},
		{
			"id": 9,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "",
					"type": "NONE"
				},
				"id": 9,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 3,
				"target_pin": 24
			}
		},
		{
			"id": 10,
			"value": {
				"constant": 2,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 10,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 4,
				"target_pin": -1
			}
		},
		{
			"id": 11,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 11,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 4,
				"target_pin": 1
			}
		},
		{
			"id": 12,
			"value": {
				"constant": 3,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "INTEGER"
				},
				"id": 12,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 7,
				"target_pin": -1
			}
		},
		{
			"id": 13,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "in",
					"type": "NONE"
				},
				"id": 13,
				"next_pin": 14,
				"next_target_pin": -1,
				"node": 5,
				"target_pin": 26
			}
		},
		{
			"id": 14,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "WILDCARD",
					"name": "value",
					"type": "NONE"
				},
				"id": 14,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 5,
				"target_pin": 7
			}
		},
		{
			"id": 15,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "out",
					"type": "NONE"
				},
				"id": 15,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 5,
				"target_pin": 3
			}
		},
		{
			"id": 16,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "INTEGER"
				},
				"id": 16,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 7,
				"target_pin": 17
			}
		},
		{
			"id": 17,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "value",
					"type": "INTEGER"
				},
				"id": 17,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 1,
				"target_pin": 16
			}
		},
		{
			"id": 18,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "",
					"type": "NONE"
				},
				"id": 18,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 1,
				"target_pin": -1
			}
		},
		{
			"id": 24,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "",
					"type": "NONE"
				},
				"id": 24,
				"next_pin": 25,
				"next_target_pin": -1,
				"node": 9,
				"target_pin": 9
			}
		},
		{
			"id": 25,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "condition",
					"type": "BOOL"
				},
				"id": 25,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 9,
				"target_pin": 31
			}
		},
		{
			"id": 26,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "do",
					"type": "NONE"
				},
				"id": 26,
				"next_pin": 27,
				"next_target_pin": -1,
				"node": 9,
				"target_pin": 13
			}
		},
		{
			"id": 27,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "then",
					"type": "NONE"
				},
				"id": 27,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 9,
				"target_pin": 0
			}
		},
		{
			"id": 29,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "INTEGER"
				},
				"id": 29,
				"next_pin": 30,
				"next_target_pin": 8,
				"node": 11,
				"target_pin": 7
			}
		},
		{
			"id": 30,
			"value": {
				"constant": 9,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "INTEGER"
				},
				"id": 30,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 11,
				"target_pin": -1
			}
		},
		{
			"id": 31,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 31,
				"next_pin": -1,
				"next_target_pin": -1,
				"node": 11,
				"target_pin": 25
			}
		}
	]
}