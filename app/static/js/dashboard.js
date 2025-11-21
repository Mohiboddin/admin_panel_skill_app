$(function () {
  //  fetching user engagement data
    fetch('/admin_engagement', {
    method: 'GET', // or 'PUT'
    headers: {
    "content-type": "application/json ;charset=utf-8",
    }
    })
    .then(response => response.json())
    .then(data => {
    console.log('Success:', data);
    if(data["code"]==1)
        bar_chart_display(data["data"])
    else
        {
            $(document).Toasts('create', {
                class: 'bg-warning',
                title: 'Warning',
                body: 'Something went worng'
              })
        }
    })
    .catch((error) => {
    console.error('Error:', error);
    });

    //  fetching number of users  data
    fetch('/admin_user_count', {
      method: 'GET', // or 'PUT'
      headers: {
      "content-type": "application/json ;charset=utf-8",
      }
      })
      .then(response => response.json())
      .then(data => {
      console.log('Success:', data);
      if(data["code"]==1)
          pie_chart_display(data["data"])
      else if(data["code"]==2)
          {
              $(document).Toasts('create', {
                  class: 'bg-warning',
                  title: 'Warning',
                  body: 'Something went worng'
                })
          }
      })
      .catch((error) => {
      console.error('Error:', error);
      });
  

      //  fetching number of users live data
    fetch('/admin_user_live', {
      method: 'GET', // or 'PUT'
      headers: {
      "content-type": "application/json ;charset=utf-8",
      }
      })
      .then(response => response.json())
      .then(data => {
      console.log('Success:', data);
      if(data["code"]==1)
          line_chart_display_1st_time(data["data"])
      else if(data["code"]==2)
          {
              $(document).Toasts('create', {
                  class: 'bg-warning',
                  title: 'Warning',
                  body: 'Something went worng'
                })
          }
      })
      .catch((error) => {
      console.error('Error:', error);
      });
  

   

});
// this array is used to shift the data for realtime graph
var array_data=[]

function line_chart_display_1st_time(data){
  array_data=[data.twelve,data.eleven,data.ten,data.nine,data.eight,data.seven,data.six,data.five,data.four,data.three,data.two,data.one ]
  plot_line_chart(array_data)
}

function plot_line_chart(data){
//-------------
    //- LINE CHART -
    //--------------
    
    var LineChartData = {
      labels  : ['6-min ago', '5-min-30-sec ago','5-min ago','4-min-30-sec ago','4-min ago','3-min-30-sec ago','3-min ago','2-min-30-sec ago','2-min ago','1-min-30-sec ago', '1-min ago','30-sec ago'],
      datasets: [
        {
          label               : 'Number of Users ',
          backgroundColor     : 'rgba(60,141,188,0.9)',
          borderColor         : 'rgba(60,141,188,0.8)',
          pointRadius          : 5,
          pointColor          : '#3b8bba',
          pointStrokeColor    : 'rgba(60,141,188,1)',
          pointHighlightFill  : '#fff',
          pointHighlightStroke: 'rgba(60,141,188,1)',
          data                : data
        }
      ]
    }

    var lineChartCanvas = $('#lineChart').get(0).getContext('2d')
    var lineChartData = $.extend(true, {}, LineChartData)
    var temp0 = LineChartData.datasets[0]


    lineChartData.datasets[0] = temp0

    var lineChartOptions = {
      elements: {
        line: {
            tension: 0
        }
    },
      responsive              : true,
      maintainAspectRatio     : false,
      datasetFill             : false
    }


    lineChartData.datasets[0].fill = false;

    var lineChart = new Chart(lineChartCanvas, {
      type: 'line',
      data: lineChartData,
      options: lineChartOptions,
      scales: {
        yAxes: [{
            ticks: {
                beginAtZero: true,
                stepSize: 1
            }
        }]
    }
    })
    setInterval(line_chart_set_timer, 30000);
    
}

function line_chart_set_timer(){
  fetch('/admin_user_live_single_interval', {
    method: 'GET', // or 'PUT'
    headers: {
    "content-type": "application/json ;charset=utf-8",
    }
    })
    .then(response => response.json())
    .then(data => {
    console.log('Success:', data);
    if(data["code"]==1)
        line_chart_display_2nd_time(data["data"])
    else
        {
            $(document).Toasts('create', {
                class: 'bg-warning',
                title: 'Warning',
                body: 'Something went worng'
              })
        }
    })
    .catch((error) => {
    console.error('Error:', error);
    });

}

function line_chart_display_2nd_time(data){

  array_data.push.apply(array_data, array_data.splice(0,1));
  array_data[11]=data.one
  plot_line_chart_realtime(array_data)
  
}

function plot_line_chart_realtime(data){
  //-------------
      //- LINE CHART -
      //--------------
      
      var LineChartData = {
        labels  : ['6-min ago', '5-min-30-sec ago','5-min ago','4-min-30-sec ago','4-min ago','3-min-30-sec ago','3-min ago','2-min-30-sec ago','2-min ago','1-min-30-sec ago', '1-min ago','30-sec ago'],
        datasets: [
          {
            label               : 'Number of Users ',
            backgroundColor     : 'rgba(60,141,188,0.9)',
            borderColor         : 'rgba(60,141,188,0.8)',
            pointRadius          : 5,
            pointColor          : '#3b8bba',
            pointStrokeColor    : 'rgba(60,141,188,1)',
            pointHighlightFill  : '#fff',
            pointHighlightStroke: 'rgba(60,141,188,1)',
            data                : data
          }
        ]
      }
  
      var lineChartCanvas = $('#lineChart').get(0).getContext('2d')
      var lineChartData = $.extend(true, {}, LineChartData)
      var temp0 = LineChartData.datasets[0]
  
  
      lineChartData.datasets[0] = temp0
  
      var lineChartOptions = {
        elements: {
          line: {
              tension: 0
          }
      },
        responsive              : true,
        maintainAspectRatio     : false,
        datasetFill             : false,
        animation: {
          duration: 0
      }
      }
  
  
      lineChartData.datasets[0].fill = false;
  
      var lineChart = new Chart(lineChartCanvas, {
        type: 'line',
        data: lineChartData,
        options: lineChartOptions,
      
      })
      
  }
  

var myDate = new Date();
var myDay = myDate.getDay();

var weekday = ['Sunday', 'Monday', 'Tuesday','Wednesday', 'Thursday', 'Friday', 'Saturday'];

function plot_data(posts){
  console.log("we are in the plotting function")
  d=[]
  for (a=0; a<posts.length;a++){
    console.log(posts[a].date)
    day_num= new Date(posts[a].date).getDay();
    d[day_num]=posts[a].count

  }
  console.log(d)
  return d
}

function bar_chart_display(data){
  console.log(data.post)

  post_data=plot_data(data.post);
  post_data_modified_array=[post_data[(myDay+1)%7], post_data[(myDay+2)%7], post_data[(myDay+3)%7], post_data[(myDay+4)%7], post_data[(myDay+5)%7], post_data[(myDay+6)%7], post_data[myDay]]
  comment_data=plot_data(data.comment);
  comment_data_modified_array=[comment_data[(myDay+1)%7], comment_data[(myDay+2)%7], comment_data[(myDay+3)%7], comment_data[(myDay+4)%7], comment_data[(myDay+5)%7], comment_data[(myDay+6)%7], comment_data[myDay]]
  like_data=plot_data(data.like);
  like_data_modified_array=[like_data[(myDay+1)%7], like_data[(myDay+2)%7], like_data[(myDay+3)%7], like_data[(myDay+4)%7], like_data[(myDay+5)%7], like_data[(myDay+6)%7], like_data[myDay]]

  var BarChartData = {


    labels  : [weekday[(myDay+1)%7], weekday[(myDay+2)%7], weekday[(myDay+3)%7], weekday[(myDay+4)%7], weekday[(myDay+5)%7], weekday[(myDay+6)%7], weekday[myDay]],
    datasets: [
      {
        label               : 'Posts',
        backgroundColor     : 'rgba(60,141,188,0.9)',
        borderColor         : 'rgba(60,141,188,0.8)',
        pointRadius          : false,
        pointColor          : '#3b8bba',
        pointStrokeColor    : 'rgba(60,141,188,1)',
        pointHighlightFill  : '#fff',
        pointHighlightStroke: 'rgba(60,141,188,1)',
        data                : post_data_modified_array
      },
      {
        label               : 'Comments',
        backgroundColor     : 'rgba(210, 214, 222, 1)',
        borderColor         : 'rgba(210, 214, 222, 1)',
        pointRadius         : false,
        pointColor          : 'rgba(210, 214, 222, 1)',
        pointStrokeColor    : '#c1c7d1',
        pointHighlightFill  : '#fff',
        pointHighlightStroke: 'rgba(220,220,220,1)',
        data                : comment_data
      },
      {
        label               : 'Likes',
        backgroundColor     : 'rgba(60,141,188,0.5)',
        borderColor         : 'rgba(60,141,188,0.5)',
        pointRadius         : false,
        pointColor          : 'rgba(60,141,188,0.5)',
        pointStrokeColor    : 'rgba(60,141,188,0.5)',
        pointHighlightFill  : '#fff',
        pointHighlightStroke: 'rgba(60,141,188,0.5)',
        data                : like_data
      },
    ]
  }

   //-------------
  //- BAR CHART -
  //-------------
  var barChartCanvas = $('#barChart').get(0).getContext('2d')
  var barChartData = $.extend(true, {}, BarChartData)
  var temp0 = BarChartData.datasets[0]
  var temp1 = BarChartData.datasets[1]
  var temp2 = BarChartData.datasets[2]

  barChartData.datasets[0] = temp0
  barChartData.datasets[1] = temp1
  barChartData.datasets[2] = temp2

  var barChartOptions = {
    responsive              : true,
    maintainAspectRatio     : false,
    datasetFill             : false,
    scales: {
      yAxes: [{
          ticks: {
              beginAtZero: true,
              stepSize: 1
          }
      }]
  }
  }

  new Chart(barChartCanvas, {
    type: 'bar',
    data: barChartData,
    options: barChartOptions
  })

}


function pie_chart_display(data){
    //-------------
    //- DONUT CHART -
    //-------------
    // Get context with jQuery - using jQuery's .get() method.

    console.log(data)
    $("#total_users_count").html("Total Users: " + data["total_users"])


    var donutChartCanvas = $('#donutChart').get(0).getContext('2d')
    var donutData        = {
      labels: [
          'Students',
          'Alumni',
          'Staff',
      ],
      datasets: [
        {
          data: [data.student,data.alumni,data.staff],
          backgroundColor : ['#f56954', '#00a65a', '#f39c12'],
        }
      ]
    }
    var donutOptions     = {
      maintainAspectRatio : false,
      responsive : true,
    }
    //Create pie or douhnut chart
    // You can switch between pie and douhnut using the method below.
    new Chart(donutChartCanvas, {
      type: 'doughnut',
      data: donutData,
      options: donutOptions
    })
}
