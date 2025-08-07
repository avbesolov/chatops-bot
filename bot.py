import os
import logging
import threading
import time
from dotenv import load_dotenv
from telegram import Update, InlineKeyboardButton, InlineKeyboardMarkup, BotCommandScopeDefault
from telegram.ext import Updater, CommandHandler, CallbackQueryHandler, CallbackContext
import gitlab
from loguru import logger
import sys
from typing import Dict, Set

# Загрузка переменных окружения
load_dotenv()

# Настройка логирования
logger.remove()  # Удаляем стандартный обработчик
logger.add(
    sys.stderr,
    format="<green>{time:YYYY-MM-DD HH:mm:ss}</green> | <level>{level: <8}</level> | <cyan>{name}</cyan>:<cyan>{function}</cyan>:<cyan>{line}</cyan> - <level>{message}</level>",
    level="INFO"
)
logger.add(
    "logs/bot.log",
    rotation="1 day",
    retention="7 days",
    format="{time:YYYY-MM-DD HH:mm:ss} | {level: <8} | {name}:{function}:{line} - {message}",
    level="INFO"
)

# Инициализация GitLab клиента
gl = gitlab.Gitlab(
    os.getenv('GITLAB_URL'),
    private_token=os.getenv('GITLAB_TOKEN')
)

# URL GitLab для создания ссылок на проекты
GITLAB_URL = os.getenv('GITLAB_URL', '').rstrip('/')

# Список разрешенных пользователей (их Telegram ID)
ALLOWED_USERS = [int(id.strip()) for id in os.getenv('ALLOWED_USERS', '').replace(',', ' ').split() if id.strip()]

# Предопределенный список проектов
AVAILABLE_PROJECTS = {
    'users-api': 'Users API Service',
    'documents-api': 'Documents API Service',
    'dashboard-ui': 'Dashboard UI Service',
    'deploy-app': 'Deploy Application'
}

# Загрузка ID проектов из переменных окружения
PROJECT_IDS = {
    'users-api': os.getenv('GITLAB_PROJECT_USERS_API_ID'),
    'documents-api': os.getenv('GITLAB_PROJECT_DOCUMENTS_API_ID'),
    'dashboard-ui': os.getenv('GITLAB_PROJECT_DASHBOARD_UI_ID'),
    'deploy-app': os.getenv('GITLAB_PROJECT_DEPLOY_APP_ID')
}

# Словарь для хранения активных пайплайнов и их статусов
active_pipelines: Dict[str, Dict[str, str]] = {}  # project_key -> {pipeline_id -> status}
# Словарь для хранения chat_id для каждого пайплайна
pipeline_notifications: Dict[str, Dict[str, int]] = {}  # project_key -> {pipeline_id -> chat_id}

def start(update: Update, context: CallbackContext):
    """Обработчик команды /start"""
    user_id = update.effective_user.id
    logger.info(f"User {user_id} started the bot")

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized access attempt from user {user_id}")
        update.message.reply_text("У вас нет доступа к этому боту.")
        return

    # Устанавливаем список команд с описаниями
    commands = [
        ('start', 'Начать работу с ботом'),
        ('deploy', 'Запустить деплой проекта'),
        ('redeploy', 'Перезапустить деплой проекта'),
        ('stop_pipeline', 'Остановить пайплайн'),
        ('projects', 'Показать список доступных проектов'),
        ('active_pipelines', 'Показать список активных пайплайнов')
    ]
    context.bot.set_my_commands(commands, scope=BotCommandScopeDefault())

    update.message.reply_text(
        "Привет! Я бот для управления деплоями в GitLab.\n"
        "Доступные команды:\n"
        "/deploy - Запустить деплой проекта\n"
        "/redeploy - Перезапустить деплой проекта\n"
        "/stop_pipeline - Остановить пайплайн\n"
        "/projects - Показать список доступных проектов\n"
        "/active_pipelines - Показать список активных пайплайнов"
    )

def deploy(update: Update, context: CallbackContext):
    """Обработчик команды /deploy"""
    user_id = update.effective_user.id
    logger.info(f"User {user_id} requested deploy menu")

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized deploy attempt from user {user_id}")
        update.message.reply_text("У вас нет доступа к этому боту.")
        return

    keyboard = []
    for project_id, project_name in AVAILABLE_PROJECTS.items():
        keyboard.append([InlineKeyboardButton(project_name, callback_data=f"deploy_{project_id}")])

    reply_markup = InlineKeyboardMarkup(keyboard)
    update.message.reply_text("Выберите проект для деплоя:", reply_markup=reply_markup)

def deploy_callback(update: Update, context: CallbackContext):
    """Обработчик выбора проекта для деплоя"""
    query = update.callback_query
    user_id = query.from_user.id
    query.answer()

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized deploy callback from user {user_id}")
        query.message.reply_text("У вас нет доступа к этому боту.")
        return

    project_key = query.data.split('_')[1]
    project_name = AVAILABLE_PROJECTS.get(project_key)
    gitlab_project_id = PROJECT_IDS.get(project_key)

    if not project_name or not gitlab_project_id:
        logger.error(f"Project {project_key} not found or not configured")
        query.message.reply_text("❌ Проект не найден или не настроен в системе.")
        return

    try:
        logger.info(f"Starting deploy for project {project_name} (ID: {gitlab_project_id})")
        project = gl.projects.get(gitlab_project_id)
        pipeline = project.pipelines.create({'ref': 'main'})
        logger.success(f"Pipeline {pipeline.id} created for project {project_name}")

        # Добавляем пайплайн в отслеживание
        if project_key not in active_pipelines:
            active_pipelines[project_key] = {}
        active_pipelines[project_key][pipeline.id] = pipeline.status

        # Сохраняем chat_id для уведомлений
        if project_key not in pipeline_notifications:
            pipeline_notifications[project_key] = {}
        pipeline_notifications[project_key][pipeline.id] = query.message.chat_id

        project_url = f"{GITLAB_URL}/{project.path_with_namespace}"
        pipeline_url = f"{project_url}/-/pipelines/{pipeline.id}"

        query.message.reply_text(
            f"✅ Запущен деплой проекта <a href='{project_url}'><b>{project_name}</b></a>\n"
            f"Pipeline: <a href='{pipeline_url}'>{pipeline.id}</a>\n"
            f"Статус: <b>{pipeline.status}</b>\n"
            f"Вы будете получать уведомления об изменении статуса.",
            parse_mode='HTML',
            disable_web_page_preview=True
        )
    except Exception as e:
        logger.error(f"Error deploying project {project_name}: {str(e)}")
        query.message.reply_text(f"❌ Ошибка при запуске деплоя: {str(e)}")

def redeploy(update: Update, context: CallbackContext):
    """Обработчик команды /redeploy"""
    user_id = update.effective_user.id
    logger.info(f"User {user_id} requested redeploy menu")

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized redeploy attempt from user {user_id}")
        update.message.reply_text("У вас нет доступа к этому боту.")
        return

    keyboard = []
    for project_id, project_name in AVAILABLE_PROJECTS.items():
        keyboard.append([InlineKeyboardButton(project_name, callback_data=f"redeploy_{project_id}")])

    reply_markup = InlineKeyboardMarkup(keyboard)
    update.message.reply_text("Выберите проект для передеплоя:", reply_markup=reply_markup)

def redeploy_callback(update: Update, context: CallbackContext):
    """Обработчик выбора проекта для передеплоя"""
    query = update.callback_query
    user_id = query.from_user.id
    query.answer()

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized redeploy callback from user {user_id}")
        query.message.reply_text("У вас нет доступа к этому боту.")
        return

    project_key = query.data.split('_')[1]
    project_name = AVAILABLE_PROJECTS.get(project_key)
    gitlab_project_id = PROJECT_IDS.get(project_key)

    if not project_name or not gitlab_project_id:
        logger.error(f"Project {project_key} not found or not configured")
        query.message.reply_text("❌ Проект не найден или не настроен в системе.")
        return

    try:
        logger.info(f"Starting redeploy for project {project_name} (ID: {gitlab_project_id})")
        project = gl.projects.get(gitlab_project_id)

        # Останавливаем все запущенные пайплайны
        running_pipelines = project.pipelines.list(status='running')
        for pipeline in running_pipelines:
            pipeline.cancel()
            logger.info(f"Cancelled running pipeline {pipeline.id} for project {project_name}")

        # Создаем новый пайплайн
        pipeline = project.pipelines.create({'ref': 'main'})
        logger.success(f"New pipeline {pipeline.id} created for project {project_name}")

        # Добавляем пайплайн в отслеживание
        if project_key not in active_pipelines:
            active_pipelines[project_key] = {}
        active_pipelines[project_key][pipeline.id] = pipeline.status

        # Сохраняем chat_id для уведомлений
        if project_key not in pipeline_notifications:
            pipeline_notifications[project_key] = {}
        pipeline_notifications[project_key][pipeline.id] = query.message.chat_id

        query.message.reply_text(
            f"✅ Перезапущен деплой проекта <b>{project_name}</b>\n"
            f"Pipeline ID: <code>{pipeline.id}</code>\n"
            f"Статус: <b>{pipeline.status}</b>\n"
            f"Вы будете получать уведомления об изменении статуса.",
            parse_mode='HTML'
        )
    except Exception as e:
        logger.error(f"Error redeploying project {project_name}: {str(e)}")
        query.message.reply_text(f"❌ Ошибка при перезапуске деплоя: {str(e)}")

def stop_pipeline(update: Update, context: CallbackContext):
    """Обработчик команды /stop_pipeline"""
    user_id = update.effective_user.id
    logger.info(f"User {user_id} requested stop pipeline menu")

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized stop pipeline attempt from user {user_id}")
        update.message.reply_text("У вас нет доступа к этому боту.")
        return

    keyboard = []
    for project_key, project_name in AVAILABLE_PROJECTS.items():
        gitlab_project_id = PROJECT_IDS.get(project_key)
        if gitlab_project_id:
            try:
                project = gl.projects.get(gitlab_project_id)
                pipelines = project.pipelines.list(status='running')
                if pipelines:
                    for pipeline in pipelines:
                        keyboard.append([
                            InlineKeyboardButton(
                                f"{project_name} - Pipeline #{pipeline.id}",
                                callback_data=f"stop_{project_key}_{pipeline.id}"
                            )
                        ])
            except Exception as e:
                logger.error(f"Error fetching pipelines for {project_name}: {str(e)}")

    if not keyboard:
        update.message.reply_text("Нет запущенных пайплайнов.")
        return

    reply_markup = InlineKeyboardMarkup(keyboard)
    update.message.reply_text("Выберите пайплайн для остановки:", reply_markup=reply_markup)

def stop_pipeline_callback(update: Update, context: CallbackContext):
    """Обработчик выбора пайплайна для остановки"""
    query = update.callback_query
    user_id = query.from_user.id
    query.answer()

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized stop pipeline callback from user {user_id}")
        query.message.reply_text("У вас нет доступа к этому боту.")
        return

    _, project_key, pipeline_id = query.data.split('_')
    project_name = AVAILABLE_PROJECTS.get(project_key)
    gitlab_project_id = PROJECT_IDS.get(project_key)

    if not project_name or not gitlab_project_id:
        logger.error(f"Project {project_key} not found or not configured")
        query.message.reply_text("❌ Проект не найден или не настроен в системе.")
        return

    try:
        logger.info(f"Stopping pipeline {pipeline_id} for project {project_name}")
        project = gl.projects.get(gitlab_project_id)
        pipeline = project.pipelines.get(pipeline_id)
        pipeline.cancel()
        logger.success(f"Pipeline {pipeline_id} stopped for project {project_name}")

        project_url = f"{GITLAB_URL}/{project.path_with_namespace}"
        pipeline_url = f"{project_url}/-/pipelines/{pipeline_id}"

        query.message.reply_text(
            f"✅ Пайплайн <a href='{pipeline_url}'>{pipeline_id}</a> в проекте "
            f"<a href='{project_url}'><b>{project_name}</b></a> остановлен.",
            parse_mode='HTML',
            disable_web_page_preview=True
        )
    except Exception as e:
        logger.error(f"Error stopping pipeline {pipeline_id} for project {project_name}: {str(e)}")
        query.message.reply_text(f"❌ Ошибка при остановке пайплайна: {str(e)}")

def list_projects(update: Update, context: CallbackContext):
    """Обработчик команды /projects"""
    user_id = update.effective_user.id
    logger.info(f"User {user_id} requested projects list")

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized projects list request from user {user_id}")
        update.message.reply_text("У вас нет доступа к этому боту.")
        return

    try:
        project_list = []
        for project_id, project_name in AVAILABLE_PROJECTS.items():
            gitlab_project_id = PROJECT_IDS.get(project_id)
            if gitlab_project_id:
                try:
                    project = gl.projects.get(gitlab_project_id)
                    project_url = f"{GITLAB_URL}/{project.path_with_namespace}"
                    project_list.append(f"• <a href='{project_url}'>{project_name}</a> (ID: <code>{gitlab_project_id}</code>)")
                except Exception as e:
                    logger.error(f"Error getting project info for {project_name}: {str(e)}")
                    project_list.append(f"• {project_name} (ID: <code>{gitlab_project_id}</code>)")
            else:
                project_list.append(f"• {project_name} (ID: <code>Не настроен</code>)")

        update.message.reply_text(
            "📋 <b>Доступные проекты:</b>\n\n" + "\n".join(project_list),
            parse_mode='HTML',
            disable_web_page_preview=True
        )
    except Exception as e:
        logger.error(f"Error listing projects: {str(e)}")
        update.message.reply_text(f"❌ Ошибка при получении списка проектов: {str(e)}")

def list_pipelines(update: Update, context: CallbackContext) -> None:
    """Показать список активных пайплайнов"""
    user_id = update.effective_user.id
    logger.info(f"User {user_id} requested active pipelines list")

    if user_id not in ALLOWED_USERS:
        logger.warning(f"Unauthorized list pipelines attempt from user {user_id}")
        update.message.reply_text("У вас нет доступа к этому боту.")
        return

    keyboard = []
    for project_key, project_name in AVAILABLE_PROJECTS.items():
        gitlab_project_id = PROJECT_IDS.get(project_key)
        if gitlab_project_id:
            try:
                project = gl.projects.get(gitlab_project_id)
                pipelines = project.pipelines.list(status='running')
                if pipelines:
                    for pipeline in pipelines:
                        keyboard.append([
                            InlineKeyboardButton(
                                f"{project_name} - Pipeline #{pipeline.id}",
                                callback_data=f"stop_{project_key}_{pipeline.id}"
                            )
                        ])
            except Exception as e:
                logger.error(f"Error fetching pipelines for {project_name}: {str(e)}")

    if not keyboard:
        update.message.reply_text("Нет запущенных пайплайнов.")
        return

    message = "📊 Активные пайплайны:\n\n"
    for project_key, project_name in AVAILABLE_PROJECTS.items():
        gitlab_project_id = PROJECT_IDS.get(project_key)
        if gitlab_project_id:
            try:
                project = gl.projects.get(gitlab_project_id)
                pipelines = project.pipelines.list(status='running')
                if pipelines:
                    for pipeline in pipelines:
                        project_url = f"{GITLAB_URL}/{project.path_with_namespace}"
                        pipeline_url = f"{project_url}/-/pipelines/{pipeline.id}"
                        message += f"🔄 <a href='{pipeline_url}'>{project_name}</a> (ID: {pipeline.id})\n"
            except Exception as e:
                logger.error(f"Error fetching pipelines for {project_name}: {str(e)}")

    update.message.reply_text(message, parse_mode='HTML', disable_web_page_preview=True)

def check_pipeline_status(updater: Updater):
    """Функция для периодической проверки статуса пайплайнов"""
    while True:
        # Создаем копию словаря для безопасной итерации
        projects_to_check = active_pipelines.copy()

        for project_key, pipelines in projects_to_check.items():
            gitlab_project_id = PROJECT_IDS.get(project_key)
            if not gitlab_project_id:
                continue

            try:
                project = gl.projects.get(gitlab_project_id)
                # Создаем копию словаря пайплайнов для безопасной итерации
                pipelines_to_check = pipelines.copy()

                for pipeline_id, old_status in pipelines_to_check.items():
                    try:
                        pipeline = project.pipelines.get(pipeline_id)
                        new_status = pipeline.status

                        if new_status != old_status:
                            logger.info(f"Pipeline {pipeline_id} status changed from {old_status} to {new_status}")

                            # Отправляем уведомление
                            chat_id = pipeline_notifications[project_key][pipeline_id]
                            status_emoji = {
                                'success': '✅',
                                'failed': '❌',
                                'canceled': '🚫',
                                'running': '⚙️',
                                'pending': '⏳',
                                'skipped': '⏭️'
                            }.get(new_status, '❓')

                            project_url = f"{GITLAB_URL}/{project.path_with_namespace}"
                            pipeline_url = f"{project_url}/-/pipelines/{pipeline_id}"

                            message = (
                                f"{status_emoji} Статус пайплайна <a href='{pipeline_url}'>{pipeline_id}</a> "
                                f"в проекте <a href='{project_url}'><b>{AVAILABLE_PROJECTS[project_key]}</b></a> изменился:\n"
                                f"Статус: <b>{new_status}</b>"
                            )

                            updater.bot.send_message(
                                chat_id=chat_id,
                                text=message,
                                parse_mode='HTML',
                                disable_web_page_preview=True
                            )

                            # Обновляем статус
                            active_pipelines[project_key][pipeline_id] = new_status

                            # Если пайплайн завершился (успешно или с ошибкой), удаляем его из отслеживания
                            if new_status in ['success', 'failed', 'canceled']:
                                if pipeline_id in active_pipelines[project_key]:
                                    del active_pipelines[project_key][pipeline_id]
                                if pipeline_id in pipeline_notifications[project_key]:
                                    del pipeline_notifications[project_key][pipeline_id]

                                # Если в проекте больше нет пайплайнов, удаляем сам проект
                                if not active_pipelines[project_key]:
                                    del active_pipelines[project_key]
                                if not pipeline_notifications[project_key]:
                                    del pipeline_notifications[project_key]

                    except Exception as e:
                        logger.error(f"Error checking pipeline {pipeline_id}: {str(e)}")

            except Exception as e:
                logger.error(f"Error checking project {project_key}: {str(e)}")

        time.sleep(30)  # Проверяем каждые 30 секунд

def main() -> None:
    """Запуск бота"""
    # Создаем директорию для логов, если её нет
    os.makedirs("logs", exist_ok=True)
    logger.info("Starting bot...")

    # Получаем токен из переменных окружения
    token = os.getenv('TELEGRAM_TOKEN')

    # Создаем updater
    updater = Updater(token, use_context=True)

    # Получаем dispatcher для регистрации обработчиков
    dispatcher = updater.dispatcher

    # Добавляем обработчики команд
    dispatcher.add_handler(CommandHandler("start", start))
    dispatcher.add_handler(CommandHandler("deploy", deploy))
    dispatcher.add_handler(CommandHandler("redeploy", redeploy))
    dispatcher.add_handler(CommandHandler("stop_pipeline", stop_pipeline))
    dispatcher.add_handler(CommandHandler("projects", list_projects))
    dispatcher.add_handler(CommandHandler("active_pipelines", list_pipelines))

    # Добавляем обработчики callback-запросов
    dispatcher.add_handler(CallbackQueryHandler(deploy_callback, pattern="^deploy_"))
    dispatcher.add_handler(CallbackQueryHandler(stop_pipeline_callback, pattern="^stop_"))
    dispatcher.add_handler(CallbackQueryHandler(redeploy_callback, pattern="^redeploy_"))

    # Запускаем поток для проверки статуса пайплайнов
    status_thread = threading.Thread(target=check_pipeline_status, args=(updater,), daemon=True)
    status_thread.start()

    # Запускаем бота
    updater.start_polling()
    logger.success("Bot started successfully")
    updater.idle()

if __name__ == '__main__':
    main()
