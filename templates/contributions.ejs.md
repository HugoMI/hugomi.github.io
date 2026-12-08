```{=html}
<ul id="contribution-links" class="contribution-links">
<% for (const item of items) {
     const entries = item["principle-entries"] || [];
     const contributions = item.principles ? [item, ...entries] : entries;
     for (const entry of contributions.filter(entry => entry.principles?.length)) {
       const href = item.path + (entry.anchor ? "#" + entry.anchor : "");
%>
  <li data-principles="<%- entry.principles.join(' ') %>"><a href="<%- href %>"><%- entry.title %></a></li>
<%   }
   } %>
</ul>
```
