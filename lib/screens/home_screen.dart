import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../database/database_helper.dart';
import '../models/activity.dart';
import '../widgets/summary_card.dart';
import 'add_activity_screen.dart';


class HomeScreen extends StatefulWidget {

  const HomeScreen({
    super.key,
  });


  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();

}



class _HomeScreenState extends State<HomeScreen> {


  List<Activity> activities = [];


  int totalCalories = 0;
  int totalDuration = 0;
  int totalWorkouts = 0;


  int weeklyDuration = 0;


  bool loading = true;



  @override
  void initState() {

    super.initState();

    loadData();

  }





  Future<void> loadData() async {


    setState(() {

      loading = true;

    });



    final all =
        await DatabaseHelper.instance
            .getActivities();



    final weekly =
        await DatabaseHelper.instance
            .getWeeklyActivities();




    setState(() {


      activities = all;



      totalCalories = all.fold(

        0,

        (sum, item) =>
            sum + item.calories,

      );



      totalDuration = all.fold(

        0,

        (sum, item) =>
            sum + item.duration,

      );



      totalWorkouts =
          all.length;




      weeklyDuration =
          weekly.fold(

            0,

            (sum, item) =>
                sum + item.duration,

          );



      loading = false;


    });


  }






  Future<void> deleteActivity(
      int id) async {


    await DatabaseHelper.instance
        .deleteActivity(id);


    loadData();


  }






  Future<void> openAddScreen() async {


    final result =
        await Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) =>
            const AddActivityScreen(),

      ),

    );



    if (result == true) {

      loadData();

    }


  }






  Future<void> openEditScreen(
      Activity activity) async {


    final result =
        await Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) =>
            AddActivityScreen(
              activity: activity,
            ),

      ),

    );



    if (result == true) {

      loadData();

    }


  }







  double getProgress() {


    if (totalDuration == 0) {

      return 0;

    }


    double value =
        totalDuration / 300;



    if (value > 1) {

      return 1;

    }



    return value;


  }







  @override
  Widget build(BuildContext context) {


    return Scaffold(


      appBar: AppBar(

        title:
            const Text(
              "Fitness Dashboard",
            ),

      ),




      floatingActionButton:
          FloatingActionButton.extended(


        onPressed:
            openAddScreen,


        icon:
            const Icon(
              Icons.add,
            ),


        label:
            const Text(
              "Add Activity",
            ),


      ),




      body: loading


          ? const Center(

              child:
                  CircularProgressIndicator(),

            )



          : RefreshIndicator(


              onRefresh:
                  loadData,



              child:
                  SingleChildScrollView(


                physics:
                    const AlwaysScrollableScrollPhysics(),



                padding:
                    const EdgeInsets.all(16),



                child:
                    Column(


                  crossAxisAlignment:
                      CrossAxisAlignment.start,



                  children: [



                    const Text(

                      "Today's Summary",

                      style:
                          TextStyle(

                        fontSize:
                            22,

                        fontWeight:
                            FontWeight.bold,

                      ),

                    ),



                    const SizedBox(
                      height: 15,
                    ),



                    SummaryCard(

                      title:
                          "Calories Burned",

                      value:
                          "$totalCalories kcal",

                      icon:
                          Icons.local_fire_department,

                      color:
                          Colors.orange,

                    ),



                    const SizedBox(
                      height: 12,
                    ),



                    SummaryCard(

                      title:
                          "Workout Time",

                      value:
                          "$totalDuration min",

                      icon:
                          Icons.timer,

                      color:
                          Colors.blue,

                    ),



                    const SizedBox(
                      height: 12,
                    ),



                    SummaryCard(

                      title:
                          "Total Workouts",

                      value:
                          "$totalWorkouts",

                      icon:
                          Icons.fitness_center,

                      color:
                          Colors.green,

                    ),



                    const SizedBox(
                      height: 25,
                    ),

                    const Text(

                      "Weekly Progress",

                      style:
                          TextStyle(

                        fontSize:
                            22,

                        fontWeight:
                            FontWeight.bold,

                      ),

                    ),



                    const SizedBox(
                      height: 15,
                    ),




                    Card(

                      child:
                          Padding(

                        padding:
                            const EdgeInsets.all(18),


                        child:
                            Column(

                          crossAxisAlignment:
                              CrossAxisAlignment.start,


                          children: [



                            Row(

                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,


                              children: [


                                const Text(

                                  "Weekly Goal",

                                  style:
                                      TextStyle(

                                    fontWeight:
                                        FontWeight.bold,

                                    fontSize:
                                        16,

                                  ),

                                ),



                                Text(

                                  "${(getProgress() * 100).toInt()}%",

                                  style:
                                      const TextStyle(

                                    fontWeight:
                                        FontWeight.bold,

                                  ),

                                ),


                              ],


                            ),




                            const SizedBox(
                              height: 15,
                            ),





                            ClipRRect(

                              borderRadius:
                                  BorderRadius.circular(20),


                              child:
                                  LinearProgressIndicator(


                                value:
                                    getProgress(),


                                minHeight:
                                    12,


                              ),

                            ),




                            const SizedBox(
                              height: 15,
                            ),




                            Text(

                              "$weeklyDuration minutes completed this week",

                              style:
                                  const TextStyle(

                                color:
                                    Colors.grey,

                              ),

                            ),



                          ],


                        ),

                      ),


                    ),




                    const SizedBox(
                      height: 25,
                    ),




                    const Text(

                      "Calories Graph",

                      style:
                          TextStyle(

                        fontSize:
                            22,

                        fontWeight:
                            FontWeight.bold,

                      ),

                    ),




                    const SizedBox(
                      height: 15,
                    ),





                    Card(

                      child:
                          Padding(

                        padding:
                            const EdgeInsets.all(16),


                        child:
                            SizedBox(

                          height:
                              250,


                          child:
                              BarChart(



                            BarChartData(



                              alignment:
                                  BarChartAlignment.spaceAround,



                              maxY:
                                  getMaxCalories(),




                              borderData:
                                  FlBorderData(

                                show:
                                    false,

                              ),




                              gridData:
                                  const FlGridData(

                                show:
                                    true,

                              ),





                              titlesData:
                                  FlTitlesData(




                                bottomTitles:
                                    AxisTitles(


                                  sideTitles:
                                      SideTitles(


                                    showTitles:
                                        true,



                                    getTitlesWidget:
                                        (value, meta) {


                                      int index =
                                          value.toInt();



                                      if(index <
                                          activities.length) {


                                        return Text(

                                          activities[index]
                                              .category
                                              .substring(0,1),

                                        );


                                      }



                                      return const Text("");



                                    },

                                  ),

                                ),





                                leftTitles:
                                    const AxisTitles(


                                  sideTitles:
                                      SideTitles(


                                    showTitles:
                                        true,

                                  ),

                                ),




                                rightTitles:
                                    const AxisTitles(


                                  sideTitles:
                                      SideTitles(


                                    showTitles:
                                        false,

                                  ),

                                ),





                                topTitles:
                                    const AxisTitles(


                                  sideTitles:
                                      SideTitles(


                                    showTitles:
                                        false,

                                  ),

                                ),



                              ),





                              barGroups:


                                  List.generate(

                                activities.length,


                                (index) {



                                  final activity =
                                      activities[index];



                                  return BarChartGroupData(


                                    x:
                                        index,



                                    barRods: [


                                      BarChartRodData(


                                        toY:
                                            activity.calories.toDouble(),



                                        width:
                                            18,



                                        borderRadius:
                                            BorderRadius.circular(6),



                                      ),


                                    ],


                                  );


                                },

                              ),



                            ),


                          ),


                        ),


                      ),


                    ),



                    const SizedBox(
                      height: 25,
                    ),

                    const Text(

                      "Recent Activities",

                      style:
                          TextStyle(

                        fontSize:
                            22,

                        fontWeight:
                            FontWeight.bold,

                      ),

                    ),



                    const SizedBox(
                      height: 15,
                    ),





                    activities.isEmpty


                        ? Card(

                            child:
                                Padding(

                              padding:
                                  const EdgeInsets.all(20),


                              child:
                                  const Center(

                                child:
                                    Text(

                                  "No activities added yet",

                                  style:
                                      TextStyle(

                                    color:
                                        Colors.grey,

                                  ),

                                ),

                              ),


                            ),

                          )





                        : ListView.builder(


                            shrinkWrap:
                                true,


                            physics:
                                const NeverScrollableScrollPhysics(),



                            itemCount:
                                activities.length,



                            itemBuilder:
                                (context, index) {



                              final activity =
                                  activities[index];





                              return Card(



                                margin:
                                    const EdgeInsets.only(
                                      bottom: 12,
                                    ),




                                child:
                                    ListTile(



                                  leading:
                                      CircleAvatar(


                                    backgroundColor:
                                        Colors.green,


                                    child:
                                        Icon(

                                      getCategoryIcon(
                                          activity.category),

                                      color:
                                          Colors.white,

                                    ),


                                  ),





                                  title:
                                      Text(

                                    activity.title,

                                    style:
                                        const TextStyle(

                                      fontWeight:
                                          FontWeight.bold,

                                    ),

                                  ),





                                  subtitle:
                                      Text(

                                    "${activity.category} • "
                                    "${activity.duration} min • "
                                    "${activity.calories} kcal",

                                  ),





                                  trailing:
                                      PopupMenuButton(



                                    itemBuilder:
                                        (context) => [




                                      const PopupMenuItem(

                                        value:
                                            "edit",

                                        child:
                                            Row(

                                          children: [

                                            Icon(
                                              Icons.edit,
                                            ),

                                            SizedBox(
                                              width: 10,
                                            ),

                                            Text(
                                              "Edit",
                                            ),

                                          ],

                                        ),

                                      ),





                                      const PopupMenuItem(

                                        value:
                                            "delete",

                                        child:
                                            Row(

                                          children: [

                                            Icon(
                                              Icons.delete,
                                            ),

                                            SizedBox(
                                              width: 10,
                                            ),

                                            Text(
                                              "Delete",
                                            ),

                                          ],

                                        ),

                                      ),



                                    ],





                                    onSelected:
                                        (value) {



                                      if(value == "edit") {


                                        openEditScreen(
                                            activity);


                                      }



                                      if(value == "delete") {


                                        showDeleteDialog(
                                            activity.id!);


                                      }



                                    },


                                  ),



                                ),


                              );



                            },


                          ),


                  ],


                ),


              ),


            ),


    );


  }






  double getMaxCalories() {



    if(activities.isEmpty) {

      return 100;

    }



    int max =
        activities
            .map(
              (e) => e.calories,
            )
            .reduce(
              (a,b) => a > b ? a : b,
            );



    return (max + 100).toDouble();


  }






  IconData getCategoryIcon(
      String category) {



    switch(category) {



      case "Running":
        return Icons.directions_run;



      case "Walking":
        return Icons.directions_walk;



      case "Cycling":
        return Icons.directions_bike;



      case "Gym":
        return Icons.fitness_center;



      case "Yoga":
        return Icons.self_improvement;



      case "Swimming":
        return Icons.pool;



      default:
        return Icons.sports;



    }


  }







  void showDeleteDialog(int id) {



    showDialog(


      context:
          context,


      builder:
          (context) {



        return AlertDialog(



          title:
              const Text(
                "Delete Activity?",
              ),




          content:
              const Text(
                "Are you sure you want to delete this activity?",
              ),





          actions: [




            TextButton(



              onPressed:
                  () {


                Navigator.pop(context);


              },



              child:
                  const Text(
                    "Cancel",
                  ),



            ),






            ElevatedButton(



              onPressed:
                  () {



                Navigator.pop(context);



                deleteActivity(id);



              },



              child:
                  const Text(
                    "Delete",
                  ),



            ),




          ],



        );


      },


    );


  }



}