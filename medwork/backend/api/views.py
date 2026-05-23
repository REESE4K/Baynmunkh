from rest_framework.decorators import api_view
from rest_framework.response import Response
from django.contrib.auth.hashers import make_password, check_password
from .models import User, Task, TaskReminder
from .serializers import UserSerializer, TaskSerializer
from .models import Task, TaskCompletion

@api_view(['DELETE'])
def delete_reminder(request, id):
    reminder = TaskReminder.objects.filter(id=id).first()

    if reminder is None:
        return Response({"error": "Reminder not found"}, status=404)

    task = reminder.task
    reminder.delete()

    # Хэрвээ тухайн task дээр reminder огт үлдээгүй бол task-ийг бас устгана
    if not task.reminders.exists():
        task.delete()

    return Response({"message": "Reminder deleted"}, status=200)

@api_view(['POST'])
def toggle_task_completion(request):

    task_id = request.data.get("task_id")
    date = request.data.get("date")

    completion, created = TaskCompletion.objects.get_or_create(
        task_id=task_id,
        date=date,
    )

    completion.is_done = not completion.is_done
    completion.save()

    return Response({
        "success": True,
        "is_done": completion.is_done,
    })

@api_view(['POST'])
def register(request):
    email = request.data.get('email')
    password = request.data.get('password')

    if not email or not password:
        return Response({"error": "Email болон password шаардлагатай"}, status=400)

    if User.objects.filter(email=email).exists():
        return Response({"error": "Ийм email бүртгэлтэй байна"}, status=400)

    user = User.objects.create(
        email=email,
        password=make_password(password),
    )
    return Response(UserSerializer(user).data, status=201)


@api_view(['POST'])
def login(request):
    email = request.data.get('email')
    password = request.data.get('password')

    user = User.objects.filter(email=email).first()
    if user is None:
        return Response({"error": "Имэйл буруу"}, status=400)

    if not check_password(password, user.password):
        return Response({"error": "Нууц үг буруу"}, status=400)

    return Response(UserSerializer(user).data, status=200)


@api_view(['GET'])
def user_detail(request, user_id):
    user = User.objects.filter(id=user_id).first()
    if user is None:
        return Response({"error": "User not found"}, status=404)

    return Response({
        "id": user.id,
        "email": user.email,
    })


@api_view(['POST'])
def change_password(request, user_id):
    user = User.objects.filter(id=user_id).first()
    if user is None:
        return Response({"error": "User not found"}, status=404)

    old_password = request.data.get('old_password')
    new_password = request.data.get('new_password')
    confirm_password = request.data.get('confirm_password')

    if not old_password or not new_password or not confirm_password:
        return Response({"error": "Бүх талбарыг бөглөнө үү"}, status=400)

    if not check_password(old_password, user.password):
        return Response({"error": "Хуучин нууц үг буруу байна"}, status=400)

    if new_password != confirm_password:
        return Response({"error": "Шинэ нууц үг таарахгүй байна"}, status=400)

    if len(new_password) < 6:
        return Response({"error": "Шинэ нууц үг хамгийн багадаа 6 тэмдэгт байна"}, status=400)

    user.password = make_password(new_password)
    user.save()

    return Response({"success": True, "message": "Нууц үг амжилттай солигдлоо"})

@api_view(['POST'])
def change_email(request, user_id):
    user = User.objects.filter(id=user_id).first()
    if user is None:
        return Response({"error": "User not found"}, status=404)

    new_email = request.data.get('email')

    if not new_email:
        return Response({"error": "Email шаардлагатай"}, status=400)

    if User.objects.filter(email=new_email).exclude(id=user_id).exists():
        return Response({"error": "Энэ email бүртгэлтэй байна"}, status=400)

    user.email = new_email
    user.save()

    return Response({
        "success": True,
        "message": "Email амжилттай солигдлоо",
        "email": user.email,
    }, status=200)

@api_view(['GET'])
def get_tasks(request, user_id):
    tasks = Task.objects.filter(user_id=user_id).prefetch_related(
        'reminders',
        'completions'
    ).order_by('-created_at')

    return Response(TaskSerializer(tasks, many=True).data)  


@api_view(['GET'])
def task_detail(request, id):
    task = Task.objects.filter(id=id).prefetch_related('reminders').first()
    if task is None:
        return Response({"error": "Task not found"}, status=404)

    return Response(TaskSerializer(task).data)


@api_view(['POST'])
def add_task(request):
    user = request.data.get('user')
    title = request.data.get('title')
    description = request.data.get('description', '')
    category = request.data.get('category', 'Ажил')
    reminders = request.data.get('reminders', [])

    print("REQUEST DATA:", request.data)
    print("REMINDERS:", reminders)

    if not user or not title:
        return Response({"error": "user болон title шаардлагатай"}, status=400)

    task = Task.objects.create(
    user_id=user,
    title=title,
    description=description,
    category=category,
)

    for item in reminders:
        day_of_week = item.get('day_of_week')
        time = item.get('time')

        if day_of_week and time:
            TaskReminder.objects.create(
                task=task,
                day_of_week=day_of_week,
                time=time,
            )

    task = Task.objects.filter(id=task.id).prefetch_related('reminders').first()
    return Response(TaskSerializer(task).data, status=201)

@api_view(['DELETE'])
def delete_task(request, id):
    task = Task.objects.filter(id=id).first()
    if task is None:
        return Response({"error": "Task not found"}, status=404)

    task.delete()
    return Response({"message": "Deleted"}, status=200)