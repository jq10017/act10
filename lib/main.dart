import 'package:flutter/material.dart';
import 'database_helper.dart';

// Global database helper
final dbHelper = DatabaseHelper();

Future<void> main() async {
	WidgetsFlutterBinding.ensureInitialized();
	await dbHelper.init();
	runApp(const MyApp());
}

class MyApp extends StatelessWidget {
	const MyApp({super.key});

	@override
	Widget build(BuildContext context) {
		return MaterialApp(
			title: 'SQFlite Demo',
			theme: ThemeData(primarySwatch: Colors.blue),
			home: const MyHomePage(),
		);
	}
}

class MyHomePage extends StatelessWidget {
	const MyHomePage({super.key});

	// homepage layout
	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: const Text('SQFlite Demo'),
			),
			body: Center(
				child: SingleChildScrollView(
					child: Column(
						mainAxisAlignment: MainAxisAlignment.center,
						children: <Widget>[
							ElevatedButton(
								onPressed: _insert,
								style: ElevatedButton.styleFrom(
									backgroundColor: Colors.blueGrey, // button background color
									foregroundColor: Colors.white, // text color
									padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(10), // rounded corners
									),
								),
								child: const Text('Insert'),
							),
							const SizedBox(height: 10),
							ElevatedButton(
								onPressed: _query,
								style: ElevatedButton.styleFrom(
									backgroundColor: Colors.redAccent, // button background color
									foregroundColor: Colors.white, // text color
									padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(10), // rounded corners
									),
								),
								child: const Text('Query All'),
							),
							const SizedBox(height: 10),
							ElevatedButton(
								onPressed: _update,
								style: ElevatedButton.styleFrom(
									backgroundColor: Colors.deepPurpleAccent, // button background color
									foregroundColor: Colors.white, // text color
									padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(10), // rounded corners
									),
								),
								child: const Text('Update'),
							),
							const SizedBox(height: 10),
							ElevatedButton(
								onPressed: _delete,
								style: ElevatedButton.styleFrom(
									backgroundColor: Colors.green, // button background color
									foregroundColor: Colors.white, // text color
									padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(10), // rounded corners
									),
								),
								child: const Text('Delete Last'),
							),
							const SizedBox(height: 10),
							ElevatedButton(
								onPressed: () => _searchById(context),
								style: ElevatedButton.styleFrom(
									backgroundColor: Colors.blueAccent, // button background color
									foregroundColor: Colors.white, // text color
									padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(10), // rounded corners
									),
								),
								child: const Text('Search by ID'),
							),
							const SizedBox(height: 10),
							ElevatedButton(
								onPressed: _deleteAll,
								style: ElevatedButton.styleFrom(
									backgroundColor: Colors.black, // button background color
									foregroundColor: Colors.red, // text color
									padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(10), // rounded corners
									),
								),
								child: const Text('Delete All Records'),
							),
						],
					),
				),
			),
		);
	}

	// Button onPressed methods

	void _insert() async {
		Map<String, dynamic> row = {
			DatabaseHelper.columnName: 'Bob',
			DatabaseHelper.columnAge: 23
		};
		final id = await dbHelper.insert(row);
		debugPrint('Inserted row id: $id');
	}

	void _query() async {
		final allRows = await dbHelper.queryAllRows();
		debugPrint('Query all rows:');
		for (final row in allRows) {
			debugPrint(row.toString());
		}
	}

	void _update() async {
		Map<String, dynamic> row = {
			DatabaseHelper.columnId: 1,
			DatabaseHelper.columnName: 'Jane',
			DatabaseHelper.columnAge: 24
		};
		final rowsAffected = await dbHelper.update(row);
		debugPrint('Updated $rowsAffected row(s)');
	}

	void _delete() async {
		final id = await dbHelper.queryRowCount();
		final rowsDeleted = await dbHelper.delete(id);
		debugPrint('Deleted $rowsDeleted row(s): row $id');
	}

	Future<void> _searchById(BuildContext context) async {
		final controller = TextEditingController();

		// Show input dialog
		await showDialog(
			context: context,
			builder: (context) => AlertDialog(
				title: const Text('Search by ID'),
				content: TextField(
					controller: controller,
					keyboardType: TextInputType.number,
					decoration: const InputDecoration(
						labelText: 'Enter ID number',
						border: OutlineInputBorder(),
					),
				),
				actions: [
					TextButton(
						onPressed: () => Navigator.pop(context),
						child: const Text('Cancel'),
					),
					TextButton(
						onPressed: () async {
							final id = int.tryParse(controller.text);
							if (id == null) {
								Navigator.pop(context);
								ScaffoldMessenger.of(context).showSnackBar(
									const SnackBar(content: Text('Please enter a valid number')),
								);
								return;
							}

							final record = await dbHelper.queryById(id);
							Navigator.pop(context);

							if (record != null) {
								showDialog(
									context: context,
									builder: (context) => AlertDialog(
										title: const Text('Record Found'),
										content: Text(record.toString()),
										actions: [
											TextButton(
												onPressed: () => Navigator.pop(context),
												child: const Text('OK'),
											),
										],
									),
								);
							} else {
								ScaffoldMessenger.of(context).showSnackBar(
									SnackBar(content: Text('No record found with ID $id')),
								);
							}
						},
						child: const Text('Search'),
					),
				],
			),
		);
	}

	void _deleteAll() async {
		final rowsDeleted = await dbHelper.deleteAll();
		debugPrint('Deleted $rowsDeleted record(s) from the table');
	}
}
