---
title: Software Architecture and Microservices
short_title: Software Architecture
module_id: architecture
summary: Follow Atlas Commerce from a single application to an incremental, evidence-driven migration.
concepts: [architecture, modular monolith, microservices, migration, Atlas Commerce]
---

This track studies how Atlas Commerce accepts orders, reserves stock, synchronizes its ERP, and notifies customers. Begin with the architecture pilot. Later lessons will expand the scenario without requiring an implementation project.

[All modules]({{ '/learn/' | relative_url }})

## Track sequence

<ol class="handbook handbook-catalog">
  {% for topic in site.data.architecture_track.topics %}
    <li>
      {% if topic.lesson %}
        {% assign lesson = site.lessons | where: 'lesson_id', topic.lesson | first %}
        <a href="{{ lesson.url | relative_url }}">{{ topic.title | escape }}</a>
          <small>{{ topic.outcome | escape }} <span data-handbook-status="{{ lesson.lesson_id | escape }}" hidden>· Complete</span></small>
      {% else %}
        <span>{{ topic.title | escape }}</span>
        <small>Planned · {{ topic.outcome | escape }}</small>
      {% endif %}
    </li>
  {% endfor %}
</ol>

{% include handbook/script.html %}
