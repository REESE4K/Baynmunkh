from django.urls import path
from . import views

urlpatterns = [
    path('register/', views.register),
    path('login/', views.login),

    path('toggle-completion/',views.toggle_task_completion,),
    path('delete-reminder/<int:id>/', views.delete_reminder),
    path('tasks/<int:user_id>/', views.get_tasks),
    path('tasks/detail/<int:id>/', views.task_detail),
    path('tasks/', views.add_task),
    path('tasks/<int:id>/delete/', views.delete_task),
    path('user/<int:user_id>/', views.user_detail),
    path('user/<int:user_id>/change-password/', views.change_password),
    path('user/<int:user_id>/change-email/', views.change_email),
]
