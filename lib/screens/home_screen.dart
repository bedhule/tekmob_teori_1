import 'package:flutter/material.dart';
import '../models/task.dart';
import 'add_task_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime currentMonth = DateTime.now();
  DateTime selectedDate = DateTime.now();

  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();

    currentMonth = DateTime.now();
    selectedDate = DateTime.now();
  }

  List<DateTime> get daysInMonth {
    int totalDays = DateUtils.getDaysInMonth(
      currentMonth.year,
      currentMonth.month,
    );

    return List.generate(
      totalDays,
      (index) => DateTime(
        currentMonth.year,
        currentMonth.month,
        index + 1,
      ),
    );
  }

  List<Task> get filteredTasks {
    return tasks.where((task) {
      List<String> splitDate = task.deadline.split("/");

      int day = int.parse(splitDate[0]);
      int month = int.parse(splitDate[1]);
      int year = int.parse(splitDate[2]);

      return day == selectedDate.day &&
          month == selectedDate.month &&
          year == selectedDate.year;
    }).toList();
  }

  void addTask(Task task) {
    setState(() {
      tasks.add(task);
    });
  }

  void deleteTask(Task task) {
    setState(() {
      tasks.remove(task);
    });
  }

  void changeMonth(int value) {
    setState(() {
      currentMonth = DateTime(
        currentMonth.year,
        currentMonth.month + value,
      );

      selectedDate = DateTime(
        currentMonth.year,
        currentMonth.month,
        1,
      );
    });
  }

  Future<void> pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;

        currentMonth = DateTime(
          pickedDate.year,
          pickedDate.month,
        );
      });
    }
  }

  String getMonthName(int month) {
    List<String> months = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember"
    ];

    return months[month - 1];
  }

  String getDayName(int day) {
    List<String> days = [
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri",
      "Sat",
      "Sun"
    ];

    return days[day - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurpleAccent,
        elevation: 5,
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 32,
        ),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddTaskScreen(),
            ),
          );

          if (result != null && result is Task) {
            addTask(result);
          }
        },
      ),

      bottomNavigationBar: Container(
        height: 25,
        color: Colors.black,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // TITLE
              const Center(
                child: Text(
                  "Reminder",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // MONTH SECTION
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => changeMonth(-1),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                  ),

                  GestureDetector(
                    onTap: pickDate,
                    child: Text(
                      "${getMonthName(currentMonth.month)} ${currentMonth.year}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () => changeMonth(1),
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // DATE LIST
              SizedBox(
                height: 110,
                child: ListView.builder(
                  controller: ScrollController(
                    initialScrollOffset: (selectedDate.day - 1) * 72,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: daysInMonth.length,
                  itemBuilder: (context, index) {
                    DateTime date = daysInMonth[index];

                    bool active = selectedDate.day == date.day &&
                        selectedDate.month == date.month &&
                        selectedDate.year == date.year;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDate = date;
                        });
                      },
                      child: Container(
                        width: 60,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          border: active
                              ? Border.all(
                                  color: Colors.deepPurpleAccent,
                                  width: 2,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              getDayName(date.weekday),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              "${date.day}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: active
                                    ? Colors.deepPurpleAccent
                                    : Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),

              // TASK LIST
              Expanded(
                child: filteredTasks.isEmpty
                    ? const Center(
                        child: Text(
                          "Tidak ada tugas",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = filteredTasks[index];

                          return GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(
                                    task: task,
                                    onDelete: () {
                                      deleteTask(task);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                              );

                              setState(() {});
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  Text(
                                    task.description,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),

                                  const SizedBox(height: 15),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        task.deadline,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.flag_outlined,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        task.priority,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }
}