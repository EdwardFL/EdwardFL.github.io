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
landing_routes = ["/", "/learn/", "/posts/linux-essentials/", "/archives/", "/categories/", "/tags/"]
routes = landing_routes.dup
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
home_ids = handbook.fetch("home_lessons")
check(home_ids.uniq == home_ids, "Duplicate homepage lesson")
home_ids.each { |id| visit.call(id, []) }
track = read_yaml(File.read("_data/architecture_track.yml")).fetch("topics")
track.each do |topic|
  id = topic["lesson"]
  check(by_id.dig(id, "module") == "architecture", "Invalid architecture track entry: #{id}") if id
end

quizzes = read_yaml(File.read("_data/handbook_quizzes.yml"))
scenarios = JSON.parse(File.read("_data/architecture_scenarios.json"))
lessons.each_key do |path|
  source = File.read(path)
  source.scan(/include handbook\/quiz\.html id="([^"]+)"/).flatten.each do |id|
    check(quizzes.key?(id), "Unknown quiz #{id} in #{path}")
  end
  source.scan(/include handbook\/(scenarios|diagram)\.html id="([^"]+)"/).each do |component, id|
    scenes = scenarios.dig(id, "scenes")
    expected = component == "scenarios" ? 2 : 1
    check(scenes && scenes.size >= expected && scenes.all? { |scene| !scene.fetch("flows").empty? },
          "Invalid #{component} #{id} in #{path}")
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
home = Nokogiri::HTML5(File.read(File.join(root, "index.html")))
home_urls = home.css(".roadmap-lesson h3 a").map { |link| link["href"] }
expected_home_urls = home_ids.map { |id| "#{base_url}/learn/#{by_id.fetch(id).fetch('module')}/#{id}/" }
check(home_urls == expected_home_urls, "Homepage learning cards are incomplete")
check(home.css(".roadmap-home a").any? { |link| link["href"] == "#{base_url}/learn/" },
      "Homepage is missing the roadmap link")

index = JSON.parse(File.read(File.join(root, "assets/js/data/search.json")))
urls = index.map { |entry| entry.fetch("url") }
check(urls.uniq == urls, "Duplicate search URLs")
(routes - landing_routes).each do |route|
  check(urls.include?(base_url + route), "Missing search entry: #{base_url + route}")
end

puts "Checked #{routes.size} routes and #{index.size} search entries."
