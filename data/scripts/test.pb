{
	"constants": [
		{
			"id": 0,
			"value": {
				"type": "STRING",
				"value": "Hello World!"
			}
		},
		{
			"id": 2,
			"value": {
				"type": "STRING",
				"value": "Hello World!"
			}
		}
	],
	"nodes": [
		{
			"id": 0,
			"value": {
				"definition_id": 2786141184,
				"first_in_pin": 0,
				"first_out_pin": 1,
				"id": 0,
				"position": [
					23.950001,
					23.125
				]
			}
		},
		{
			"id": 1,
			"value": {
				"definition_id": 3910214448,
				"first_in_pin": 2,
				"first_out_pin": 4,
				"id": 1,
				"position": [
					37.208824,
					23.23135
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
					39.162498,
					32.75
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
					52.108944,
					31.660086
				]
			}
		}
	],
	"pins": [
		{
			"id": 0,
			"value": {
				"constant": 0,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 0,
				"next_pin": -1,
				"node": 0,
				"target_pin": -1
			}
		},
		{
			"id": 1,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 1,
				"next_pin": -1,
				"node": 0,
				"target_pin": 2
			}
		},
		{
			"id": 2,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 2,
				"next_pin": 3,
				"node": 1,
				"target_pin": 1
			}
		},
		{
			"id": 3,
			"value": {
				"constant": 2,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 3,
				"next_pin": -1,
				"node": 1,
				"target_pin": -1
			}
		},
		{
			"id": 4,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 4,
				"next_pin": -1,
				"node": 1,
				"target_pin": 14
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
				"node": 3,
				"target_pin": 13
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
				"node": 5,
				"target_pin": 9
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
				"node": 5,
				"target_pin": 4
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
				"node": 5,
				"target_pin": -1
			}
		}
	]
}