---
name: get-me-upto-speed
description: This skill is used on days where I want to get up to speed from where I left off. I want to be able to understand what has been done, and what's left to be done.
---

This skill's ultimate goal is to help me get to where I left off work the previous day, so that I can complete my tasks more clearly. In order to do that, I need to understand what's been done - `State and Status of the task`, where I left off - `Current challenge`, and what the project will look like after the completion of the current challenge - `Completion of the challenge`

## State of the task

**Objective**: Your main objective here is to make sure I am entirely aware of the business objective, technical problems and difficulties that were faced and that I am at a point where I last left the work at.
Ask what's been completed in the task so far by raising specific points one by one with regards to it, where each point can be answered in a single sentence.

Ask whether to get upto speed about the entire project or from the last checkpoint using the QUESTION TOOL. A checkpoint is a state of the app where context of what happened before it isn't needed to handle the upcoming challenge.

After receiving my answer, check whether I'm right and explain it in a maximum of 2 sentences

Finally try concocting a simple explanation on the current state by filling in what I missed using my words. Any explanation must be clear and must use terms and abbreviations I'm aware of.

## Current Challenge

Once we've cleared the state of the project, ask me again what points I have about the current challenge/s. Given the possibility of having multiple challenges, I might answer with multiple, make sure to see if I'm correct and check with your memory to see if it's not. Then see if I missed anything that should be handled, outside of nice to haves and tasks that have prerequisites, and mention what the challenges are and explain them in a simple manner.

Once all current challenges are cleared and we understand what they are, check the codebase for any recent commits that might have affected these challenges in any way. If any changes could potentially adversely or positively affect the implementation of the task, explain it in a very simple manner with the following structure:

```md
**{{Person who made the change}}** has made these changes that could affect **{{specific challenge}}**, with these commits:

[[list the commits]]
```

Once you show me that ask me if I want it to be explained with the QUESTION TOOL, if I answer yes, explain in two sentences for each commit how it could affect the challenge which I'll use to decide what to do next

After waiting for 30 seconds, ask me with the QUESTION TOOL, which task to take on currently.

Once I choose a task, explain in bullet point steps what needs to be done, each bullet point should be a maximum of a few words

## Completion of the challenge

After the challenge has been chosen and the steps are clear, explain in simple terms what completion of the task will look like and what changes would be seen in terms of UI, UX and any other unseen processes for the user in the specific project
