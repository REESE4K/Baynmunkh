from rest_framework import serializers
from .models import User, Task, TaskReminder, TaskCompletion


class TaskCompletionSerializer(serializers.ModelSerializer):
    class Meta:
        model = TaskCompletion
        fields = '__all__'


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = '__all__'


class TaskReminderSerializer(serializers.ModelSerializer):
    class Meta:
        model = TaskReminder
        fields = '__all__'


class TaskSerializer(serializers.ModelSerializer):
    reminders = TaskReminderSerializer(many=True, read_only=True)
    completions = TaskCompletionSerializer(many=True, read_only=True)

    class Meta:
        model = Task
        fields = '__all__'  