class Api::TasksController < ApplicationController
  before_action :set_task, only: %i[show update destroy]

  # GET /api/tasks
  # Optional query params: status (completed|pending)
  def index
    tasks = filtered_tasks.recent

    render json: {
      data: tasks,
      meta: {
        total_count: tasks.size,
        status_filter: params[:status] || "all"
      }
    }
  end

  # GET /api/tasks/:id
  def show
    render json: { data: @task }
  end

  # POST /api/tasks
  def create
    task = Task.new(task_params)

    if task.save
      render json: { data: task }, status: :created
    else
      render json: {
        error: "Validation Failed",
        message: task.errors.full_messages,
        status: 422
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/tasks/:id
  def update
    if @task.update(task_params)
      render json: { data: @task }
    else
      render json: {
        error: "Validation Failed",
        message: @task.errors.full_messages,
        status: 422
      }, status: :unprocessable_entity
    end
  end

  # DELETE /api/tasks/:id
  def destroy
    @task.destroy
    head :no_content
  end

  private

  def set_task
    @task = Task.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :completed)
  end

  def filtered_tasks
    tasks = case params[:status]
    when "completed" then Task.completed
    when "pending"   then Task.pending
    else Task.all
    end

    if params[:search].present?
      search_term = "%#{params[:search]}%"
      tasks = tasks.where("title LIKE ? OR description LIKE ?", search_term, search_term)
    end

    tasks
  end
end