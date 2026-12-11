{
	"constants": [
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
			"id": 9,
			"value": {
				"type": "INTEGER",
				"value": 10
			}
		}
	],
	"globals": {
		"index": 4
	},
	"nodes": [
		{
			"id": 0,
			"value": {
				"definition_id": 3276500972,
				"first_in_pin": 0,
				"first_out_pin": 2,
				"id": 0,
				"position": [
					56.162502,
					32.625
				]
			}
		},
		{
			"id": 1,
			"value": {
				"definition_id": 3217568396,
				"first_in_pin": -1,
				"first_out_pin": 3,
				"id": 1,
				"position": [
					26.82773,
					21.707804
				]
			}
		},
		{
			"id": 2,
			"value": {
				"definition_id": 2339325169,
				"first_in_pin": 4,
				"first_out_pin": 6,
				"id": 2,
				"position": [
					47.375,
					22.875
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
					4.599998,
					34.6875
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
					56.575001,
					26.4375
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
					36.233944,
					22.785088
				]
			}
		},
		{
			"id": 6,
			"value": {
				"definition_id": 3217568396,
				"first_in_pin": -1,
				"first_out_pin": 7,
				"id": 6,
				"position": [
					26.950411,
					15.268716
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
					38.315037,
					15.009833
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
					20.0625,
					32.75
				]
			}
		},
		{
			"id": 10,
			"value": {
				"definition_id": 3217568396,
				"first_in_pin": -1,
				"first_out_pin": 28,
				"id": 10,
				"position": [
					3.016498,
					28.637688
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
					10.67481,
					27.168465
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
				"node": 0,
				"target_pin": 26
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
				"node": 0,
				"target_pin": -1
			}
		},
		{
			"id": 3,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "out",
					"type": "INTEGER"
				},
				"id": 3,
				"next_pin": -1,
				"node": 1,
				"target_pin": 14
			}
		},
		{
			"id": 4,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "",
					"type": "NONE"
				},
				"id": 4,
				"next_pin": 5,
				"node": 2,
				"target_pin": 15
			}
		},
		{
			"id": 5,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "value",
					"type": "INTEGER"
				},
				"id": 5,
				"next_pin": -1,
				"node": 2,
				"target_pin": 16
			}
		},
		{
			"id": 6,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "",
					"type": "NONE"
				},
				"id": 6,
				"next_pin": -1,
				"node": 2,
				"target_pin": -1
			}
		},
		{
			"id": 7,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "out",
					"type": "INTEGER"
				},
				"id": 7,
				"next_pin": -1,
				"node": 6,
				"target_pin": 8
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
				"node": 5,
				"target_pin": 27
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
				"target_pin": 3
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
				"target_pin": 4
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
				"node": 7,
				"target_pin": 5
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
					"name": "finished",
					"type": "NONE"
				},
				"id": 26,
				"next_pin": 27,
				"node": 9,
				"target_pin": 0
			}
		},
		{
			"id": 27,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "body",
					"type": "NONE"
				},
				"id": 27,
				"next_pin": -1,
				"node": 9,
				"target_pin": 13
			}
		},
		{
			"id": 28,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "out",
					"type": "INTEGER"
				},
				"id": 28,
				"next_pin": -1,
				"node": 10,
				"target_pin": 29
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
				"node": 11,
				"target_pin": 28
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
				"node": 11,
				"target_pin": 25
			}
		}
	]
}