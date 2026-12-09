# frozen_string_literal: true

require "date"
require "json"
require "nokogiri"
require "yaml"

def check(condition, message)
  abort message unless condition
end

def read_yaml(text)
  YAML.safe_load(text, permitted_classes: [Date])
end

def documents(glob)
  Dir.glob(glob).to_h do |path|
    front_matter = File.read(path).match(/\A---\s*\n(.*?)\n---/m)
    check(front_matter, "Missing front matter: #{path}")
    [path, read_yaml(front_matter[1])]
  end
end

root = ARGV.fetch(0, "_site")
base_url = ARGV.fetch(1, "")
handbook = read_yaml(File.read("_data/handbook.yml"))
catalog_ids = handbook.fetch("catalog").map { |entry| entry.fetch("id") }
check(catalog_ids.uniq == catalog_ids, "Duplicate curriculum modules")

modules = documents("_modules/*.md")
modules.each do |path, data|
  slug = File.basename(path, ".md")
  check(data.fetch("module_id") == slug && catalog_ids.include?(slug), "Invalid module: #{path}")
end

lessons = documents("_lessons/*/*.md")
by_id = {}
routes = ["/learn/", "/posts/linux-essentials/"]
routes.concat(modules.keys.map { |path| "/learn/#{File.basename(path, '.md')}/" })
orders = {}

lessons.each do |path, data|
  id = data.fetch("lesson_id")
  module_id = File.basename(File.dirname(path))
  check(id == File.basename(path, ".md") && !by_id.key?(id), "Missing or duplicate lesson ID: #{path}")
  check(data.fetch("module") == module_id && modules.key?("_modules/#{module_id}.md"), "Unknown lesson module: #{path}")
  order = data.fetch("order")
  check(order.is_a?(Integer) && !orders.key?([module_id, order]), "Invalid lesson order: #{path}")
  orders[[module_id, order]] = true
  %w[title summary].each { |field| check(!data.fetch(field).strip.empty?, "Missing #{field}: #{path}") }
  %w[concepts objectives versions].each do |field|
    check(data.fetch(field).is_a?(Array) && !data.fetch(field).empty?, "Missing #{field}: #{path}")
  end
  check(data.fetch("reviewed_on").is_a?(Date), "Invalid review date: #{path}")
  by_id[id] = data
  routes << "/learn/#{module_id}/#{id}/"
end

visited = {}
visit = lambda do |id, ancestors|
  check(by_id.key?(id), "Unknown lesson reference: #{id}")
  check(!ancestors.include?(id), "Cyclic lesson prerequisites: #{(ancestors + [id]).join(' → ')}")
  return if visited[id]

  by_id.fetch(id).fetch("prerequisites").each { |parent| visit.call(parent, ancestors + [id]) }
  visited[id] = true
end
by_id.each_key { |id| visit.call(id, []) }
sequence = handbook.fetch("pilot_sequence")
check(sequence.uniq == sequence, "Duplicate pilot lesson")
sequence.each { |id| visit.call(id, []) }

quizzes = read_yaml(File.read("_data/handbook_quizzes.yml"))
lessons.each_key do |path|
  File.read(path).scan(/include handbook\/quiz\.html id="([^"]+)"/).flatten.each do |id|
    check(quizzes.key?(id), "Unknown quiz #{id} in #{path}")
  end
end

check(routes.uniq == routes, "Duplicate published routes")
routes.each do |route|
  output = File.join(root, route.delete_prefix("/"), "index.html")
  check(File.file?(output), "Missing generated page: #{output}")
end

catalog_page = Nokogiri::HTML5(File.read(File.join(root, "learn/index.html")))
check(catalog_page.css(".handbook-catalog > li").size == catalog_ids.size, "Incomplete generated roadmap")
first_lesson = by_id.fetch(sequence.first)
start_url = "#{base_url}/learn/#{first_lesson.fetch('module')}/#{sequence.first}/"
check(catalog_page.at_css(".handbook-actions a")&.[]("href") == start_url, "Invalid handbook start link")

index = JSON.parse(File.read(File.join(root, "assets/js/data/search.json")))
urls = index.map { |entry| entry.fetch("url") }
check(urls.uniq == urls, "Duplicate search URLs")
(routes - ["/learn/"]).each do |route|
  check(urls.include?(base_url + route), "Missing search entry: #{base_url + route}")
end

puts "Checked #{routes.size} routes and #{index.size} search entries."
