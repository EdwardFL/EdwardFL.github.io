---
title: Learn
icon: fas fa-book-open
order: 0
---

<div class="handbook">
  <p class="handbook-intro">Study Java backend fundamentals and follow Atlas Commerce through the decisions behind a monolith-to-microservices migration.</p>
  {% assign first_lesson_id = site.data.handbook.pilot_sequence | first %}
  {% assign first_lesson = site.lessons | where: 'lesson_id', first_lesson_id | first %}
  <div class="handbook-actions">
    <a class="btn btn-primary" href="{{ first_lesson.url | relative_url }}">Start with Java 25</a>
    <a class="btn btn-outline-primary" href="{{ first_lesson.url | relative_url }}" data-handbook-resume hidden>Resume lesson</a>
  </div>
  <div data-handbook-progress hidden>
    <p data-handbook-count aria-live="polite"></p>
    <button class="btn btn-outline-secondary" type="button" data-handbook-reset>Reset progress</button>
  </div>
  <h2>Curriculum</h2>
  <ol class="handbook-catalog">
    {% for entry in site.data.handbook.catalog %}
      {% assign module_page = site.modules | where: 'module_id', entry.id | first %}
      <li id="{{ entry.id | escape }}">
        {% if module_page %}
          <a href="{{ module_page.url | relative_url }}">{{ entry.title | escape }}</a>
          <small>{{ module_page.summary | escape }}</small>
        {% else %}
          <span>{{ entry.title | escape }}</span>
          <small>{% if entry.priority %}Priority · {% endif %}Planned</small>
        {% endif %}
      </li>
    {% endfor %}
  </ol>
  <div hidden>
    {% for lesson in site.lessons %}
      <a data-handbook-destination="{{ lesson.lesson_id | escape }}" href="{{ lesson.url | relative_url }}">{{ lesson.title | escape }}</a>
    {% endfor %}
  </div>
</div>
{% include handbook/script.html %}
