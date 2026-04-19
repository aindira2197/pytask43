class ThreadPoolTaskManager:
    def __init__(self, max_workers):
        self.max_workers = max_workers
        self.task_queue = []
        self.threads = []

    def submit_task(self, task):
        self.task_queue.append(task)

    def start_workers(self):
        for _ in range(self.max_workers):
            thread = Thread(target=self.execute_task)
            thread.start()
            self.threads.append(thread)

    def execute_task(self):
        while True:
            if self.task_queue:
                task = self.task_queue.pop(0)
                task()
            else:
                break

    def join_workers(self):
        for thread in self.threads:
            thread.join()

class Thread:
    def __init__(self, target):
        import threading
        self.thread = threading.Thread(target=target)

    def start(self):
        self.thread.start()

    def join(self):
        self.thread.join()

def example_task():
    import time
    print("Task started")
    time.sleep(2)
    print("Task finished")

if __name__ == "__main__":
    task_manager = ThreadPoolTaskManager(5)
    for _ in range(10):
        task_manager.submit_task(example_task)
    task_manager.start_workers()
    task_manager.join_workers()