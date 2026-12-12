---
layout: default
title: Bracket Documentation
permalink: /
---

<p class="intro">Language notes and design drafts, organized by topic.</p>

<h2 class="section-heading">Explore the docs</h2>

{% assign documentation_pages = site.pages | where_exp: "item", "item.name contains '.md'" | where_exp: "item", "item.url != '/'" | sort: "title" %}
<ul class="topic-index">
{% for doc_page in documentation_pages %}
	<li><a class="topic-link" href="{{ doc_page.url | relative_url }}"><span class="topic-number">{% if forloop.index < 10 %}0{% endif %}{{ forloop.index }}</span><span class="topic-name">{{ doc_page.title | default: doc_page.name | remove: '.md' | replace: '-', ' ' | capitalize | escape }}</span>{% unless doc_page.draft == false %}<span class="topic-status">Draft</span>{% endunless %}</a></li>
{% endfor %}
</ul>