{
	"constants": [
		{
			"id": 1,
			"value": {
				"type": "FLOAT",
				"value": 0
			}
		},
		{
			"id": 2,
			"value": {
				"type": "FLOAT",
				"value": 0
			}
		}
	],
	"nodes": [
		{
			"id": 0,
			"value": {
				"definition_id": 2521855094,
				"first_in_pin": -1,
				"first_out_pin": 0,
				"id": 0,
				"position": [
					17,
					26.125
				]
			}
		},
		{
			"id": 1,
			"value": {
				"definition_id": 1850013899,
				"first_in_pin": 1,
				"first_out_pin": 3,
				"id": 1,
				"position": [
					34.4375,
					26.0625
				]
			}
		},
		{
			"id": 2,
			"value": {
				"definition_id": 3735783304,
				"first_in_pin": 4,
				"first_out_pin": 6,
				"id": 2,
				"position": [
					23.875,
					21.875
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
					"name": "",
					"type": "NONE"
				},
				"id": 0,
				"next_pin": -1,
				"node": 0,
				"target_pin": 1
			}
		},
		{
			"id": 1,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "in",
					"type": "NONE"
				},
				"id": 1,
				"next_pin": 2,
				"node": 1,
				"target_pin": 0
			}
		},
		{
			"id": 2,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "number",
					"type": "FLOAT"
				},
				"id": 2,
				"next_pin": -1,
				"node": 1,
				"target_pin": 6
			}
		},
		{
			"id": 3,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "EXEC",
					"name": "out",
					"type": "NONE"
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
				"constant": 1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "FLOAT"
				},
				"id": 4,
				"next_pin": 5,
				"node": 2,
				"target_pin": -1
			}
		},
		{
			"id": 5,
			"value": {
				"constant": 2,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "FLOAT"
				},
				"id": 5,
				"next_pin": -1,
				"node": 2,
				"target_pin": -1
			}
		},
		{
			"id": 6,
			"value": {
				"constant": -1,
				"definition": {
					"kind": "VALUE",
					"name": "",
					"type": "FLOAT"
				},
				"id": 6,
				"next_pin": -1,
				"node": 2,
				"target_pin": 2
			}
		}
	]
}