from django.db import models


class User(models.Model):
    email = models.EmailField(unique=True)
    password = models.CharField(max_length=255)

    def __str__(self):
        return self.email


class Task(models.Model):
    CATEGORY_CHOICES = [
        ('Ажил', 'Ажил'),
        ('Эм', 'Эм'),
        ('Хоол', 'Хоол'),
    ]

    user = models.ForeignKey(User, on_delete=models.CASCADE)
    title = models.CharField(max_length=100)
    description = models.TextField(blank=True, null=True)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES, default='Ажил')
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"[{self.category}] {self.title}"


class TaskReminder(models.Model):
    DAY_CHOICES = [
        ('Даваа', 'Даваа'),
        ('Мягмар', 'Мягмар'),
        ('Лхагва', 'Лхагва'),
        ('Пүрэв', 'Пүрэв'),
        ('Баасан', 'Баасан'),
        ('Бямба', 'Бямба'),
        ('Ням', 'Ням'),
    ]

    task = models.ForeignKey(Task, on_delete=models.CASCADE, related_name='reminders')
    day_of_week = models.CharField(max_length=20, choices=DAY_CHOICES)
    time = models.TimeField()

    def __str__(self):
        return f"{self.task.title} - {self.day_of_week} {self.time}"

class TaskCompletion(models.Model):
    task = models.ForeignKey(
        'Task',
        on_delete=models.CASCADE,
        related_name='completions'
    )

    date = models.DateField()

    is_done = models.BooleanField(default=False)

    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('task', 'date')

    def __str__(self):
        return f"{self.task.title} - {self.date}"       