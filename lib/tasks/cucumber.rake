begin
  require "cucumber/rake/task"

  Cucumber::Rake::Task.new(:cucumber) do |t|
    t.cucumber_opts = ["features", "--format", "pretty"]
  end

  task test: [:spec, :cucumber]
rescue LoadError
  desc "Cucumber is not available"
  task :cucumber do
    abort "Cucumber is not available. Run `bundle install` first."
  end
end
