{
	"constants": [
		{
			"id": 0,
			"value": {
				"type": "BOOL",
				"value": false
			}
		},
		{
			"id": 1,
			"value": {
				"type": "STRING",
				"value": "YAY"
			}
		},
		{
			"id": 2,
			"value": {
				"type": "STRING",
				"value": "NO"
			}
		},
		{
			"id": 3,
			"value": {
				"type": "BOOL",
				"value": false
			}
		},
		{
			"id": 5,
			"value": {
				"type": "BOOL",
				"value": false
			}
		},
		{
			"id": 6,
			"value": {
				"type": "BOOL",
				"value": true
			}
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
					51.662502,
					19.8125
				]
			}
		},
		{
			"id": 1,
			"value": {
				"definition_id": 1654150992,
				"first_in_pin": 3,
				"first_out_pin": 5,
				"id": 1,
				"position": [
					30.768749,
					25.4375
				]
			}
		},
		{
			"id": 2,
			"value": {
				"definition_id": 2786141184,
				"first_in_pin": 7,
				"first_out_pin": 8,
				"id": 2,
				"position": [
					35.637501,
					33.25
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
					19.224998,
					33.25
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
					36.325001,
					15.4375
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
					51.983944,
					31.722586
				]
			}
		},
		{
			"id": 6,
			"value": {
				"definition_id": 2991017723,
				"first_in_pin": 12,
				"first_out_pin": 17,
				"id": 6,
				"position": [
					21.6875,
					21.75
				]
			}
		},
		{
			"id": 7,
			"value": {
				"definition_id": 1759059854,
				"first_in_pin": 18,
				"first_out_pin": 20,
				"id": 7,
				"position": [
					11.1875,
					24.8125
				]
			}
		},
		{
			"id": 8,
			"value": {
				"definition_id": 1759059854,
				"first_in_pin": 21,
				"first_out_pin": 23,
				"id": 8,
				"position": [
					11.1875,
					16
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
				"target_pin": 6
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
					"kind": "EXEC",
					"name": "",
					"type": "NONE"
				},
				"id": 3,
				"next_pin": 4,
				"node": 1,
				"target_pin": 9
			}
		},
		{
			"id": 4,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "condition",
					"type": "BOOL"
				},
				"id": 4,
				"next_pin": -1,
				"node": 1,
				"target_pin": 17
			}
		},
		{
			"id": 5,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "true",
					"type": "NONE"
				},
				"id": 5,
				"next_pin": 6,
				"node": 1,
				"target_pin": 13
			}
		},
		{
			"id": 6,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "false",
					"type": "NONE"
				},
				"id": 6,
				"next_pin": -1,
				"node": 1,
				"target_pin": 0
			}
		},
		{
			"id": 7,
			"value": {
				"constant": 1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 7,
				"next_pin": -1,
				"node": 2,
				"target_pin": -1
			}
		},
		{
			"id": 8,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "STRING"
				},
				"id": 8,
				"next_pin": -1,
				"node": 2,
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
				"target_pin": 3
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
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 12,
				"next_pin": 16,
				"node": 6,
				"target_pin": 20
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
				"target_pin": 5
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
				"target_pin": 8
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
		},
		{
			"id": 16,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 16,
				"next_pin": -1,
				"node": 6,
				"target_pin": 23
			}
		},
		{
			"id": 17,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 17,
				"next_pin": -1,
				"node": 6,
				"target_pin": 4
			}
		},
		{
			"id": 18,
			"value": {
				"constant": 0,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 18,
				"next_pin": 19,
				"node": 7,
				"target_pin": -1
			}
		},
		{
			"id": 19,
			"value": {
				"constant": 5,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 19,
				"next_pin": -1,
				"node": 7,
				"target_pin": -1
			}
		},
		{
			"id": 20,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 20,
				"next_pin": -1,
				"node": 7,
				"target_pin": 12
			}
		},
		{
			"id": 21,
			"value": {
				"constant": 3,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 21,
				"next_pin": 22,
				"node": 8,
				"target_pin": -1
			}
		},
		{
			"id": 22,
			"value": {
				"constant": 6,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 22,
				"next_pin": -1,
				"node": 8,
				"target_pin": -1
			}
		},
		{
			"id": 23,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "BOOL"
				},
				"id": 23,
				"next_pin": -1,
				"node": 8,
				"target_pin": 16
			}
		}
	]
}